//! Pinned Dagger engine version. Matches the SKILL.md dagger-api-version.
//!
//! When bumping:
//!   1. Update `engine_version` here.
//!   2. Capture the new engine's schema and regenerate (docs/build.md).
//!   3. Commit the schema and the regenerated `sdk/lib/src/gen.zig`.
//!   4. Bump the SDK minor version.

pub const engine_version: [:0]const u8 = "v0.21.9";

/// SDK version for `--label dagger.io/sdk.version:x.y.z` metadata.
/// Kept in sync with build.zig.zon by hand (no file-embed in zon).
pub const sdk_version: [:0]const u8 = "0.3.5";

/// SDK major version for compatibility checks.
pub const VERSION_MAJOR = 0;

/// SDK minor version for feature releases.
pub const VERSION_MINOR = 3;

/// SDK patch version for bugfix releases.
pub const VERSION_PATCH = 5;

pub const sdk_name: []const u8 = "zig";
