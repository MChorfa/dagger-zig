package codegen

import (
	"os"
	"os/exec"
	"path/filepath"
	"testing"
)

// A module author who imports the generated bindings and resolves every
// declaration in them. The types must be the SDK's own, so that values obtained
// through either import can be mixed.
const userModuleImportingBindings = `const std = @import("std");
const sdk = @import("dagger_sdk");
const dagger = @import("dagger");

comptime {
    @setEvalBranchQuota(10_000);
    for (std.meta.declarations(dagger)) |d| {
        const name = if (@hasField(@TypeOf(d), "name")) d.name else d;
        _ = @field(dagger, name);
    }
    if (dagger.Container != sdk.Container) @compileError("bindings define their own Container");
}

const Demo = struct {
    pub fn base(self: *const Demo, ctx: *dagger.module.Context) !dagger.Container {
        _ = self;
        const ctr = try ctx.container();
        return ctr.from("alpine:3.20", .{});
    }
};

pub fn main(init: std.process.Init) !void {
    return dagger.module.serve(init, Demo{});
}
`

// The generated files are only useful if a project that uses them compiles, so
// build one the way ModuleRuntime does: with the SDK library linked in as
// .dagger-sdk-lib. Set ZIG to test with a compiler other than the one on PATH.
func TestGeneratedProjectCompilesWhenItImportsTheBindings(t *testing.T) {
	zig := os.Getenv("ZIG")
	if zig == "" {
		found, err := exec.LookPath("zig")
		if err != nil {
			t.Skip("zig is not on PATH")
		}
		zig = found
	}
	lib, err := filepath.Abs("../lib")
	if err != nil {
		t.Fatal(err)
	}

	for _, tc := range []struct{ name, buildZig, step string }{
		{"module", UserModuleBuildZig(), "module-runtime"},
		{"client", UserClientBuildZig(), "install"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			dir := t.TempDir()
			for path, content := range map[string]string{
				"main.zig":                       userModuleImportingBindings,
				"build.zig":                      tc.buildZig,
				"build.zig.zon":                  UserModuleBuildZigZon(),
				"internal/dagger/dagger.gen.zig": GeneratedModuleBindings(),
			} {
				full := filepath.Join(dir, path)
				if err := os.MkdirAll(filepath.Dir(full), 0o755); err != nil {
					t.Fatal(err)
				}
				if err := os.WriteFile(full, []byte(content), 0o644); err != nil {
					t.Fatal(err)
				}
			}
			if err := os.Symlink(lib, filepath.Join(dir, ".dagger-sdk-lib")); err != nil {
				t.Fatal(err)
			}

			cmd := exec.Command(zig, "build", tc.step)
			cmd.Dir = dir
			if out, err := cmd.CombinedOutput(); err != nil {
				t.Fatalf("zig build %s: %v\n%s", tc.step, err, out)
			}
		})
	}
}
