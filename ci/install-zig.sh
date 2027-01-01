#!/bin/sh
# Install Zig on Alpine. The pipeline builds with the version the SDK uses for modules,
# and also runs the tests with the oldest one the library supports.
#
#     install-zig.sh [0.17.1|0.16.0]
#
# The checksums are from https://ziglang.org/download/index.json
set -eu

version=${1:-0.17.1}
arch=$(uname -m)
case "$version-$arch" in
  0.17.1-x86_64) sum=3581863e3cbcfd0fce0efc682ce7e9e93da96668a977791d356a26d2a7e9b17a ;;
  0.17.1-aarch64) sum=a1546d5646eb184437918d6635ca6b762a0e889eac09cef720ee7a1ed3fe7795 ;;
  0.16.0-x86_64) sum=70e49664a74374b48b51e6f3fdfbf437f6395d42509050588bd49abe52ba3d00 ;;
  0.16.0-aarch64) sum=ea4b09bfb22ec6f6c6ceac57ab63efb6b46e17ab08d21f69f3a48b38e1534f17 ;;
  *) echo "no checksum for Zig $version on $arch" >&2; exit 1 ;;
esac

apk add --no-cache curl tar xz
name="zig-$arch-linux-$version"
curl -fsSL -o /tmp/zig.tar.xz "https://ziglang.org/download/$version/$name.tar.xz"
echo "$sum  /tmp/zig.tar.xz" | sha256sum -c -
tar -xJf /tmp/zig.tar.xz -C /usr/local
rm /tmp/zig.tar.xz
ln -sf "/usr/local/$name/zig" /usr/local/bin/zig
zig version
