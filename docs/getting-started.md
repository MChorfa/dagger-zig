# Getting Started

This guide uses the SDK from `main` with Zig 0.16 or 0.17 and Dagger v0.21.9.
The generated API changed after v0.4.0, so these examples do not compile with
that release. See [Upgrading from dagger-zig 0.4](migration.md#upgrading-from-dagger-zig-04).

A live Dagger engine is required to run the pipeline, but compilation can run
offline once dependencies are cached.

## 1. Add the SDK

Create a project and let Zig calculate and record the dependency hash:

```bash
mkdir my-pipeline
cd my-pipeline
zig init
zig fetch --save=dagger_sdk git+https://github.com/MChorfa/dagger-zig
```

Keep the generated fingerprint and paths in `build.zig.zon`. The top-level
`.version` describes **your package** (for example, `0.1.0`), independently of
the SDK release. Commit the URL and hash emitted by `zig fetch`; do not copy a
placeholder hash. `build.zig.zon` uses Zig Object Notation, not JSON.

`zig fetch` pins the current commit of `main`, so later changes there do not
affect your build until you fetch again.

Replace `build.zig` with:

```zig
const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const sdk = b.dependency("dagger_sdk", .{
        .target = target,
        .optimize = optimize,
    });
    const exe = b.addExecutable(.{
        .name = "my-pipeline",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .link_libc = true,
            .imports = &.{.{ .name = "dagger_sdk", .module = sdk.module("dagger_sdk") }},
        }),
    });
    b.installArtifact(exe);
    const run = b.addRunArtifact(exe);
    b.step("run", "Run the pipeline").dependOn(&run.step);
}
```

## 2. Open a client

Replace `src/main.zig` with:

```zig
const std = @import("std");
const dagger = @import("dagger_sdk");

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;

    var client = try dagger.connect(gpa, io, .{});
    defer client.close();

    // Unwrap each fallible builder call before selecting the next method.
    const ctr = try client.dag().container(.{});
    const alpine = try ctr.from("alpine:latest", .{});
    const exec = try alpine.withExec(&.{ "echo", "hello from zig" }, .{});
    const out = try exec.stdout();
    defer gpa.free(out);

    std.debug.print("{s}", .{out});
}
```

## 3. Build and run

```bash
zig build
dagger run -- zig build run
```

To run the equivalent example directly from a dagger-zig repository checkout:

```bash
dagger run -- zig build run-first-pipeline
```

## What to read next

- [Examples](examples.md) for more pipeline patterns
- [Module Authoring](module-authoring.md) for turning Zig structs into Dagger modules
- [Async Patterns](async-patterns.md) for concurrent fan-out
