const std = @import("std");
const dagger = @import("dagger_sdk");

pub const SarifReporter = struct {
    pub fn generateSarif(
        self: *const SarifReporter,
        ctx: *dagger.module.Context,
        tool_name: []const u8,
        rule_id: []const u8,
        message: []const u8,
        level: []const u8,
    ) !dagger.File {
        _ = self;
        const report = .{
            .version = "2.1.0",
            .runs = .{.{
                .tool = .{ .driver = .{ .name = tool_name } },
                .results = .{.{ .ruleId = rule_id, .message = .{ .text = message }, .level = level }},
            }},
        };
        const content = try std.json.Stringify.valueAlloc(ctx.allocator(), report, .{});

        var container = try ctx.container();
        container = try container.from("alpine:latest", .{});
        container = try container.withNewFile("/report.sarif", content, .{});

        return try container.file("/report.sarif", .{});
    }
};

pub fn main(init: std.process.Init) !void {
    return dagger.module.serve(init, SarifReporter{});
}
