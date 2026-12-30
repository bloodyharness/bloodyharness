#!/bin/sh
# Makes the files of a release in build/release/. GitHub runs this, see .github/workflows/release.yml.
#
#   scripts/release.sh check v0.1.0    whether the tag is the version that the programs say
#   scripts/release.sh macos           BloodyHarness-macos-arm64.zip and the servers for other machines, on a Mac
#   scripts/release.sh linux           bloodyharness-linux-x86_64.tar.gz, on Linux
#   scripts/release.sh sums            install.sh, uninstall.sh and SHA256SUMS, for the files that are there
#
# macos and linux need build/servers/. The apps get only its list, with the address of this release, and download a server
# from there when a machine needs it. So they must be the very files that are in the list.
set -eu
cd "$(dirname "$0")/.."
wgpu_licence=c7fea58d1cfe49634cd92e54fc10a9d871f4b275321a4cd8c09e449122caaeb4
out=$PWD/build/release
give_up() { echo "release: $1" >&2; exit 1; }
checksum() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
mkdir -p "$out"
version=$(sed -n 's/^pub const RELEASE: str = "\(.*\)"$/\1/p' packages/protocol/types.blood)

# Makes build/server-list/, for the app.
make_list() {
    [ -f build/servers/programs.json ] || give_up "run scripts/build-servers.sh first"
    rm -rf build/server-list
    mkdir build/server-list
    sed "1s|^{|{\"from\": \"https://github.com/bloodyharness/bloodyharness/releases/download/v$version\", |" build/servers/programs.json >build/server-list/programs.json
    grep -q "^{\"from\": .*/v$version\", \"version\": " build/server-list/programs.json || give_up "programs.json has another form than expected"
}
# $1: the folder of the server's list in the app that was built
check_list() {
    [ "$(ls "$1" 2>/dev/null)" = programs.json ] || give_up "$1 should have only programs.json"
    grep -qF "\"$(build/bloodyharness-server --version)\"" "$1/programs.json" || give_up "build/servers/ is of another version"
}
case ${1:-} in
    check)
        [ "${2:-}" = "v$version" ] || give_up "the tag is ${2:-missing}, but RELEASE in packages/protocol/types.blood is $version"
        ;;
    macos)
        make_list
        APP_SERVERS=build/server-list scripts/build-app.sh
        check_list build/BloodyHarness.app/Contents/Resources/servers
        cp build/servers/bloodyharness-server-* "$out/"
        rm -f "$out/BloodyHarness-macos-arm64.zip"
        ditto -c -k --keepParent build/BloodyHarness.app "$out/BloodyHarness-macos-arm64.zip"
        ;;
    linux)
        make_list
        APP_SERVERS=build/server-list scripts/app-on-linux.sh
        folder=build/BloodyHarness
        check_list "$folder/servers"
        [ -f "$folder/libwgpu_native.so" ] || give_up "the library that draws the window is missing"
        # Without the library's headers Blood builds an app too, but one that can't open a window.
        readelf -d "$folder/bloodyharness" | grep -q 'NEEDED.*libwgpu_native' || give_up "the app was built without a window"
        curl -fsSL --proto '=https' -o "$folder/licences/wgpu-native.txt" https://raw.githubusercontent.com/gfx-rs/wgpu-native/v29.0.1.1/LICENSE.MIT
        [ "$(checksum "$folder/licences/wgpu-native.txt")" = "$wgpu_licence" ] || give_up "the licence of wgpu-native isn't the one we expect"
        # The folder isn't known yet. install.sh and packages write it.
        rm -f "$folder/bloodyharness-development.desktop"
        cp scripts/app/bloodyharness.desktop "$folder/"
        tar -czf "$out/bloodyharness-linux-x86_64.tar.gz" -C build BloodyHarness
        ;;
    sums)
        cp install.sh uninstall.sh "$out/"
        cd "$out"
        rm -f SHA256SUMS
        for file in *; do echo "$(checksum "$file")  $file"; done >"$out/../SHA256SUMS.new"
        mv "$out/../SHA256SUMS.new" SHA256SUMS
        cat SHA256SUMS
        ;;
    *) give_up "check, macos, linux or sums" ;;
esac
