//! `dagger-codegen` — generates `sdk/lib/src/gen.zig` from the Dagger
//! introspection schema.
//!
//! Usage:
//!   zig build codegen                   regenerate from the committed schema
//!   zig build codegen-check             fail if gen.zig is out of date
//!   dagger run -- zig build codegen -- --live --save-schema codegen/testdata/schema.vX.Y.Z.json
//!                                       capture a new schema, then regenerate
//!
//! `zig build codegen` passes `--schema` and `--out` for you (see `build.zig`);
//! arguments after `--` override them.
//!
//! `--schema` reads a previously captured introspection response instead of
//! connecting to a live engine. The file may be the raw GraphQL envelope
//! (`{"data":{"__schema":...}}`), a `{"__schema":...}` wrapper, or a bare
//! schema object (`{"queryType":...,"types":[...]}`).

const std = @import("std");
const dagger = @import("dagger_sdk");
const intro = @import("introspection.zig");
const emit = @import("emit.zig");

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;
    const arena = init.arena.allocator();

    const args = try init.minimal.args.toSlice(arena);

    var out_path: ?[]const u8 = null;
    var schema_path: ?[]const u8 = null;
    var save_schema_path: ?[]const u8 = null;
    var check_path: ?[]const u8 = null;
    var i: usize = 1;
    while (i < args.len) : (i += 1) {
        if (std.mem.eql(u8, args[i], "--out") and i + 1 < args.len) {
            out_path = args[i + 1];
            i += 1;
        } else if (std.mem.eql(u8, args[i], "--schema") and i + 1 < args.len) {
            schema_path = args[i + 1];
            i += 1;
        } else if (std.mem.eql(u8, args[i], "--save-schema") and i + 1 < args.len) {
            save_schema_path = args[i + 1];
            i += 1;
        } else if (std.mem.eql(u8, args[i], "--check") and i + 1 < args.len) {
            check_path = args[i + 1];
            i += 1;
        } else if (std.mem.eql(u8, args[i], "--live")) {
            schema_path = null;
        } else if (std.mem.eql(u8, args[i], "--help") or std.mem.eql(u8, args[i], "-h")) {
            var stdout = std.Io.File.stdout();
            defer stdout.close(io);
            try stdout.writeStreamingAll(io,
                \\dagger-codegen — Zig SDK code generator
                \\
                \\Usage:
                \\  dagger-codegen [--schema PATH | --live] [--save-schema PATH]
                \\                 [--out PATH | --check PATH]
                \\
                \\  --schema PATH       Read a captured introspection JSON instead of
                \\                      querying a live engine.
                \\  --live              Query a live engine; undoes an earlier --schema.
                \\  --save-schema PATH  Also write the introspection JSON that was used.
                \\  --out PATH          Output file (default: stdout).
                \\  --check PATH        Write nothing; fail if PATH differs from the
                \\                      output that would be generated.
                \\
            );
            return;
        } else {
            std.debug.print("codegen: unknown or incomplete argument '{s}' (try --help)\n", .{args[i]});
            std.process.exit(2);
        }
    }

    var body: []u8 = undefined;
    if (schema_path) |p| {
        const cwd = std.Io.Dir.cwd();
        body = try cwd.readFileAlloc(io, p, gpa, .limited(256 * 1024 * 1024));
    } else {
        var client = try dagger.connect(gpa, io, .{});
        defer client.close();
        body = try client.gql.query(intro.query);
    }
    defer gpa.free(body);

    if (save_schema_path) |p| try writeFile(io, p, body);

    var parsed = try intro.parse(arena, body);
    defer parsed.deinit();

    var emitter = emit.Emitter.init(arena);
    defer emitter.deinit();

    try emitter.emitAll(parsed.value);

    if (check_path) |p| {
        const committed = try std.Io.Dir.cwd().readFileAlloc(io, p, gpa, .limited(256 * 1024 * 1024));
        defer gpa.free(committed);
        if (std.mem.eql(u8, committed, emitter.source())) return;
        std.debug.print(
            "codegen: {s} differs from the generator's output. Do not edit it by hand; run `zig build codegen` and commit the result.\n",
            .{p},
        );
        std.process.exit(1);
    }

    if (out_path) |p| {
        try writeFile(io, p, emitter.source());
        std.debug.print("codegen: wrote {d} bytes to {s}\n", .{ emitter.source().len, p });
    } else {
        var stdout = std.Io.File.stdout();
        defer stdout.close(io);
        try stdout.writeStreamingAll(io, emitter.source());
    }
}

fn writeFile(io: std.Io, path: []const u8, bytes: []const u8) !void {
    var f = try std.Io.Dir.cwd().createFile(io, path, .{});
    defer f.close(io);
    try f.writeStreamingAll(io, bytes);
}

// `zig build test-codegen` roots its test binary here; without these references
// the tests in the imported files are never collected.
test {
    _ = intro;
    _ = emit;
}
