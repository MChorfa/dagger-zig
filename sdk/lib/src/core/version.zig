//! Pinned Dagger engine version. Matches the SKILL.md dagger-api-version.
//!
//! When bumping:
//!   1. Update `engine_version` here.
//!   2. Capture the new engine's schema and regenerate (docs/build.md).
//!   3. Commit the schema and the regenerated `sdk/lib/src/gen.zig`.
//!
//! release-please updates the SDK version on the marked lines, here and in both
//! build.zig.zon files. Do not remove the markers.

const std = @import("std");

pub const engine_version: [:0]const u8 = "v0.21.9";

/// SDK version for `--label dagger.io/sdk.version:x.y.z` metadata.
pub const sdk_version: [:0]const u8 = "0.5.0"; // x-release-please-version

/// SDK major version for compatibility checks.
pub const VERSION_MAJOR = 0; // x-release-please-major

/// SDK minor version for feature releases.
pub const VERSION_MINOR = 5; // x-release-please-minor

/// SDK patch version for bugfix releases.
pub const VERSION_PATCH = 0; // x-release-please-patch

pub const sdk_name: []const u8 = "zig";

test "sdk_version matches the numeric constants" {
    const expected = std.fmt.comptimePrint("{d}.{d}.{d}", .{ VERSION_MAJOR, VERSION_MINOR, VERSION_PATCH });
    try std.testing.expectEqualStrings(expected, sdk_version);
}
