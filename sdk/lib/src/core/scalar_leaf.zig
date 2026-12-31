//! Decoders for the single scalar at the end of a GraphQL `data` payload.
//!
//! Generated methods select one field per level, so a response is a chain of
//! one-key objects ending in the value: `{"file":{"size":1080}}`. GraphQL
//! sends `Int` and `Float` as JSON numbers and `Boolean` as a JSON boolean.
//!
//! String-encoded values are accepted too, as the generated list helpers do.
//! A string that does not parse is `MalformedResponse`. Null, any other JSON
//! type, and an object without exactly one key are `InvalidEnvelope`.

const std = @import("std");

pub const DecodeError = error{ InvalidEnvelope, MalformedResponse };

pub fn decodeInt(data: std.json.Value) DecodeError!i64 {
    return switch (try walkToLeaf(data)) {
        .integer => |n| n,
        // std.json keeps an integer too large for i64 as `number_string`.
        .string, .number_string => |s| std.fmt.parseInt(i64, s, 10) catch
            return error.MalformedResponse,
        else => error.InvalidEnvelope,
    };
}

pub fn decodeFloat(data: std.json.Value) DecodeError!f64 {
    return switch (try walkToLeaf(data)) {
        .float => |f| f,
        // A whole Float may be sent without a fraction: `1`, not `1.0`.
        .integer => |n| @floatFromInt(n),
        .string, .number_string => |s| std.fmt.parseFloat(f64, s) catch
            return error.MalformedResponse,
        else => error.InvalidEnvelope,
    };
}

pub fn decodeBool(data: std.json.Value) DecodeError!bool {
    return switch (try walkToLeaf(data)) {
        .bool => |b| b,
        .string => |s| if (std.mem.eql(u8, s, "true"))
            true
        else if (std.mem.eql(u8, s, "false"))
            false
        else
            error.MalformedResponse,
        else => error.InvalidEnvelope,
    };
}

fn walkToLeaf(data: std.json.Value) DecodeError!std.json.Value {
    var value = data;
    while (value == .object) {
        if (value.object.count() != 1) return error.InvalidEnvelope;
        value = value.object.values()[0];
    }
    return value;
}

const testing = std.testing;

fn expectDecoded(expected: anytype, comptime decode: anytype, json: []const u8) !void {
    const parsed = try std.json.parseFromSlice(std.json.Value, testing.allocator, json, .{});
    defer parsed.deinit();
    try testing.expectEqual(expected, decode(parsed.value));
}

test "decodeInt reads JSON numbers at any depth" {
    const ok = struct {
        fn ok(n: i64) DecodeError!i64 {
            return n;
        }
    }.ok;
    try expectDecoded(ok(1080), decodeInt, "1080");
    try expectDecoded(ok(-1), decodeInt, "{\"exitCode\":-1}");
    try expectDecoded(ok(0), decodeInt, "{\"a\":{\"b\":{\"c\":0}}}");
    try expectDecoded(ok(std.math.maxInt(i64)), decodeInt, "{\"size\":9223372036854775807}");
    try expectDecoded(ok(42), decodeInt, "{\"size\":\"42\"}");
}

test "decodeFloat reads fractional and whole JSON numbers" {
    const ok = struct {
        fn ok(f: f64) DecodeError!f64 {
            return f;
        }
    }.ok;
    try expectDecoded(ok(0.25), decodeFloat, "{\"a\":{\"ratio\":0.25}}");
    try expectDecoded(ok(3.0), decodeFloat, "{\"ratio\":3}");
    try expectDecoded(ok(-1.5e3), decodeFloat, "{\"ratio\":-1.5e3}");
    try expectDecoded(ok(1e20), decodeFloat, "{\"ratio\":100000000000000000000}");
    try expectDecoded(ok(2.5), decodeFloat, "{\"ratio\":\"2.5\"}");
}

test "decodeBool reads JSON booleans at any depth" {
    const ok = struct {
        fn ok(b: bool) DecodeError!bool {
            return b;
        }
    }.ok;
    try expectDecoded(ok(true), decodeBool, "{\"a\":{\"exists\":true}}");
    try expectDecoded(ok(false), decodeBool, "{\"exists\":false}");
    try expectDecoded(ok(true), decodeBool, "{\"exists\":\"true\"}");
}

test "null, wrong types and ambiguous objects are InvalidEnvelope" {
    const bad = error.InvalidEnvelope;
    inline for (.{ decodeInt, decodeFloat, decodeBool }) |decode| {
        try expectDecoded(bad, decode, "null");
        try expectDecoded(bad, decode, "{\"a\":{\"b\":null}}");
        try expectDecoded(bad, decode, "{\"a\":[1]}");
        try expectDecoded(bad, decode, "{}");
        try expectDecoded(bad, decode, "{\"a\":1,\"b\":2}");
    }
    try expectDecoded(bad, decodeInt, "{\"a\":true}");
    try expectDecoded(bad, decodeInt, "{\"a\":1.5}");
    try expectDecoded(bad, decodeFloat, "{\"a\":true}");
    try expectDecoded(bad, decodeBool, "{\"a\":1}");
}

test "values that do not parse are MalformedResponse" {
    const bad = error.MalformedResponse;
    try expectDecoded(bad, decodeInt, "{\"a\":\"many\"}");
    try expectDecoded(bad, decodeInt, "{\"a\":9223372036854775808}");
    try expectDecoded(bad, decodeFloat, "{\"a\":\"many\"}");
    try expectDecoded(bad, decodeBool, "{\"a\":\"yes\"}");
}
