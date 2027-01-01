package runtimeutil

import "fmt"

// ZigVersion is the toolchain every module built by this SDK is compiled with. Changing it
// can break modules, so it is a coordinated release. Change ci/install-zig.sh with it.
const ZigVersion = "0.17.1"

// Checksums from https://ziglang.org/download/index.json
const (
	zigSHA256X8664   = "3581863e3cbcfd0fce0efc682ce7e9e93da96668a977791d356a26d2a7e9b17a"
	zigSHA256Aarch64 = "a1546d5646eb184437918d6635ca6b762a0e889eac09cef720ee7a1ed3fe7795"
)

// InstallZigScript generates the shell script that installs Zig in the runtime container.
//
// It uses the official archive, because Docker Hub has no official Zig image, and refuses
// one whose checksum is wrong.
func InstallZigScript() string {
	return fmt.Sprintf(`set -eu
arch=$(uname -m)
case "$arch" in
  x86_64) sum=%[2]s ;;
  aarch64) sum=%[3]s ;;
  *) echo "Unsupported architecture: $arch" >&2; exit 1 ;;
esac
name="zig-$arch-linux-%[1]s"
curl -fsSL -o /tmp/zig.tar.xz "https://ziglang.org/download/%[1]s/$name.tar.xz"
echo "$sum  /tmp/zig.tar.xz" | sha256sum -c -
tar -xJf /tmp/zig.tar.xz -C /usr/local
rm /tmp/zig.tar.xz
ln -s "/usr/local/$name/zig" /usr/local/bin/zig
`, ZigVersion, zigSHA256X8664, zigSHA256Aarch64)
}
