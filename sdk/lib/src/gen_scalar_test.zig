//! Offline tests for how generated methods decode scalar responses.
//!
//! Each test calls a public generated method against a loopback HTTP server
//! that answers with one canned GraphQL response, so the whole path runs:
//! query building, transport, envelope parsing and leaf decoding. The engine
//! sends `Int` and `Boolean` as JSON numbers and booleans, never as strings.
//!
//! No field in the current schema returns a single `Float`; that decoder is
//! covered in `core/scalar_leaf.zig`.

const std = @import("std");
const testing = std.testing;
const api = @import("gen.zig");
const qb = @import("querybuilder.zig");
const gql = @import("core/graphql_client.zig");

/// Accept one connection, answer it with `body`, and close it.
fn serveOnce(io: std.Io, server: *std.Io.net.Server, body: []const u8) !void {
    const stream = try server.accept(io);
    defer stream.close(io);

    var read_buf: [16 * 1024]u8 = undefined;
    var write_buf: [1024]u8 = undefined;
    var reader = stream.reader(io, &read_buf);
    var writer = stream.writer(io, &write_buf);
    var http: std.http.Server = .init(&reader.interface, &writer.interface);

    var request = try http.receiveHead();
    try request.respond(body, .{ .keep_alive = false });
}

/// Run `call` with a query root whose only response is `body`.
fn withResponse(
    comptime T: type,
    body: []const u8,
    comptime call: fn (api.Query) anyerror!T,
) !T {
    var io_impl: std.Io.Threaded = .init(testing.allocator, .{});
    defer io_impl.deinit();
    const io = io_impl.io();

    const address = try std.Io.net.IpAddress.parse("127.0.0.1", 0);
    var server = try address.listen(io, .{});
    defer server.deinit(io);

    var client = try gql.GraphQLClient.init(testing.allocator, io, .{
        .port = server.socket.address.getPort(),
        .session_token = "test",
    }, .{ .retry_policy = .{ .max_retries = 0 } });
    defer client.deinit();

    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();

    var serving = try io.concurrent(serveOnce, .{ io, &server, body });
    defer serving.cancel(io) catch {};

    return call(.{
        .allocator = testing.allocator,
        .arena = arena.allocator(),
        .selection = &qb.Selection.root,
        .gql = &client,
    });
}

fn fileSize(q: api.Query) anyerror!i64 {
    const dir = try q.directory();
    const file = try dir.file("report.json");
    return file.size();
}

fn pathExists(q: api.Query) anyerror!bool {
    const dir = try q.directory();
    return dir.exists("report.json", null, null);
}

test "File.size decodes a JSON number nested in the selection path" {
    try testing.expectEqual(@as(i64, 1080), try withResponse(i64,
        \\{"data":{"directory":{"file":{"size":1080}}}}
    , fileSize));
}

test "Directory.exists decodes JSON true and false" {
    try testing.expect(try withResponse(bool,
        \\{"data":{"directory":{"exists":true}}}
    , pathExists));
    try testing.expect(!try withResponse(bool,
        \\{"data":{"directory":{"exists":false}}}
    , pathExists));
}

test "a null leaf is InvalidEnvelope, not zero or false" {
    try testing.expectError(error.InvalidEnvelope, withResponse(i64,
        \\{"data":{"directory":{"file":{"size":null}}}}
    , fileSize));
    try testing.expectError(error.InvalidEnvelope, withResponse(bool,
        \\{"data":{"directory":{"exists":null}}}
    , pathExists));
}

test "a leaf of the wrong type is InvalidEnvelope" {
    try testing.expectError(error.InvalidEnvelope, withResponse(i64,
        \\{"data":{"directory":{"file":{"size":true}}}}
    , fileSize));
    try testing.expectError(error.InvalidEnvelope, withResponse(bool,
        \\{"data":{"directory":{"exists":1}}}
    , pathExists));
}
