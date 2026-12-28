#!/bin/sh
# Makes the files of a release in build/release/. GitHub runs this, see .github/workflows/release.yml.
#
#   scripts/release.sh check v0.1.0    whether the tag is the version that the programs say
#   scripts/release.sh macos           BloodyHarness-macos-arm64.zip, on a Mac. Needs build/servers/
#   scripts/release.sh linux           bloodyharness-linux-x86_64.tar.gz, on Linux. Uses build/servers/ if it is there
#   scripts/release.sh sums            install.sh and SHA256SUMS, for the files that are there
set -eu
cd "$(dirname "$0")/.."
wgpu_licence=c7fea58d1cfe49634cd92e54fc10a9d871f4b275321a4cd8c09e449122caaeb4
out=$PWD/build/release
give_up() { echo "release: $1" >&2; exit 1; }
checksum() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
mkdir -p "$out"
case ${1:-} in
    check)
        version=$(sed -n 's/^pub const RELEASE: str = "\(.*\)"$/\1/p' packages/protocol/types.blood)
        [ "${2:-}" = "v$version" ] || give_up "the tag is ${2:-missing}, but RELEASE in packages/protocol/types.blood is $version"
        ;;
    macos)
        [ -f build/servers/programs.json ] || give_up "run scripts/build-servers.sh first"
        scripts/build-app.sh
        [ -d build/BloodyHarness.app/Contents/Resources/servers ] || give_up "build/servers/ is of another version"
        rm -f "$out/BloodyHarness-macos-arm64.zip"
        ditto -c -k --keepParent build/BloodyHarness.app "$out/BloodyHarness-macos-arm64.zip"
        ;;
    linux)
        scripts/app-on-linux.sh
        folder=build/BloodyHarness
        if [ -d build/servers ] && ! grep -q "\"$(build/bloodyharness-server --version)\"" build/servers/programs.json; then give_up "build/servers/ is of another version"; fi
        [ -f "$folder/libwgpu_native.so" ] || give_up "the library that draws the window is missing"
        curl -fsSL --proto '=https' -o "$folder/licences/wgpu-native.txt" https://raw.githubusercontent.com/gfx-rs/wgpu-native/v29.0.1.1/LICENSE.MIT
        [ "$(checksum "$folder/licences/wgpu-native.txt")" = "$wgpu_licence" ] || give_up "the licence of wgpu-native isn't the one we expect"
        # The folder isn't known yet. install.sh and packages write it.
        cp scripts/app/bloodyharness.desktop "$folder/"
        tar -czf "$out/bloodyharness-linux-x86_64.tar.gz" -C build BloodyHarness
        ;;
    sums)
        cp install.sh "$out/"
        cd "$out"
        rm -f SHA256SUMS
        for file in *; do echo "$(checksum "$file")  $file"; done >"$out/../SHA256SUMS.new"
        mv "$out/../SHA256SUMS.new" SHA256SUMS
        cat SHA256SUMS
        ;;
    *) give_up "check, macos, linux or sums" ;;
esac
