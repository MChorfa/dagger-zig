package runtimeutil

import (
	"os"
	"os/exec"
	"regexp"
	"strings"
	"testing"
)

func TestInstallZigScript_Downloads_ChecksBeforeUnpacking(t *testing.T) {
	script := InstallZigScript()
	check, unpack := strings.Index(script, "sha256sum -c"), strings.Index(script, "tar -xJf")
	if check == -1 || unpack == -1 || check > unpack {
		t.Fatalf("the archive must be checked before it is unpacked:\n%s", script)
	}
	if out, err := exec.Command("sh", "-n", "-c", script).CombinedOutput(); err != nil {
		t.Fatalf("not valid shell: %v\n%s", err, out)
	}
}

// The SDK and the CI pipeline are packaged apart, so each names the toolchain. They have to agree.
func TestInstallZigScript_Checksums_MatchThePipeline(t *testing.T) {
	ci, err := os.ReadFile("../../ci/install-zig.sh")
	if err != nil {
		t.Fatal(err)
	}
	if !strings.Contains(string(ci), "version=${1:-"+ZigVersion+"}") {
		t.Fatalf("ci/install-zig.sh does not install Zig %s by default", ZigVersion)
	}
	sums := regexp.MustCompile(`\b[0-9a-f]{64}\b`).FindAllString(InstallZigScript(), -1)
	if len(sums) != 2 {
		t.Fatalf("want one checksum for each architecture, got %d", len(sums))
	}
	for _, sum := range sums {
		if !strings.Contains(string(ci), sum) {
			t.Errorf("ci/install-zig.sh does not have %s", sum)
		}
	}
}
