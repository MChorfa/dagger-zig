const std = @import("std");
const dagger = @import("dagger_sdk");

/// Pinned by digest. Writes CycloneDX 1.7, which v1.14.0 did not.
const syft_image = "ghcr.io/anchore/syft:v1.58.0@sha256:1be4f32a53fdf0e20751603b88a26853044648089a017cc5cad7f5778a9fda03";

pub const SbomGenerator = struct {
    pub fn cyclonedx(
        self: *const SbomGenerator,
        ctx: *dagger.Context,
        source: dagger.Directory,
    ) !dagger.File {
        _ = self;

        var scanner = try ctx.container();
        scanner = try scanner.from(syft_image, .{});
        scanner = try scanner.withDirectory("/src", source, .{});
        scanner = try scanner.withNewFile("/results/.keep", "", .{});
        scanner = try scanner.withExec(&.{
            "/syft", "dir:/src", "-o", "cyclonedx-json@1.7=/results/sbom.cdx.json",
        }, .{});
        return scanner.file("/results/sbom.cdx.json", .{});
    }
};

pub fn main(init: std.process.Init) !void {
    return dagger.module.serve(init, SbomGenerator{});
}
