#!/bin/sh
# Builds both programs into build/. They must stay together: the app starts the server beside it.
set -eu
cd "$(dirname "$0")/.."
# pkg/ui's Linux shell uses GNU inline asm for ELF .deplibs, which Blood's -fno-gnu-inline-asm
# hardening refuses. See scripts/clang-on-linux. A Mac needs none of that.
if [ "$(uname -s)" = Linux ]; then export BLOOD_CC="${BLOOD_CC:-$PWD/scripts/clang-on-linux}"; fi
mkdir -p build
root=$PWD

# pkg/ui's Linux renderer needs wgpu-native v29 headers in /usr/local/include (Blood clears CPATH
# and checks that fetched packages' headers live inside their root or a system include dir). On
# Linux without root, show $WGPU_PREFIX/include there for the build using a user namespace; the
# compiler wrapper puts $WGPU_PREFIX/lib on the link and runtime search paths.
blood_build() (
    if [ "$(uname -s)" = Linux ] && [ ! -f /usr/local/include/webgpu/wgpu.h ] && [ ! -f /usr/include/webgpu/wgpu.h ]; then
        prefix=${WGPU_PREFIX:-}
        if [ -z "$prefix" ]; then
            if [ -f "$HOME/.local/wgpu-native/include/webgpu/wgpu.h" ] && [ -f "$HOME/.local/wgpu-native/lib/libwgpu_native.so" ]; then
                prefix=$HOME/.local/wgpu-native
            elif [ -f "$PWD/build/wgpu-native/include/webgpu/wgpu.h" ] && [ -f "$PWD/build/wgpu-native/lib/libwgpu_native.so" ]; then
                prefix=$PWD/build/wgpu-native
            else
                prefix=$HOME/.local/wgpu-native
            fi
        fi
        if [ ! -f "$prefix/include/webgpu/wgpu.h" ] || [ ! -f "$prefix/lib/libwgpu_native.so" ]; then
            echo "wgpu-native isn't in $prefix (or build/wgpu-native), so the app is built without a window. See scripts/app-on-linux.sh" >&2
        # Some systems, such as Ubuntu 24.04, let only root do this.
        elif ! command -v unshare >/dev/null 2>&1 || ! unshare -rm sh -c 'mount --bind "$1" /usr/local/include' sh "$prefix/include" 2>/dev/null; then
            echo "The app needs the headers of wgpu-native in /usr/local/include, and only root can show them there on this system. Run this, then build again:
  sudo mkdir -p /usr/local/include
  sudo cp -R '$prefix/include/webgpu' /usr/local/include/" >&2
            exit 1
        else
            export WGPU_PREFIX="$prefix"
            stage=$(mktemp -d /tmp/bh-include.XXXXXX) || exit 1
            trap 'rm -rf "$stage"' EXIT
            cp -R "$prefix/include/." "$stage/"
            # Blood checks Clang's own headers too. A user-local Clang keeps them outside /usr.
            resource=$("${BLOOD_CLANG:-clang}" -print-resource-dir)
            case "$resource" in
                /usr/*) ;;
                *) mkdir "$stage/clang-resource"
                   cp -R "$resource/include" "$stage/clang-resource/"
                   export BH_CLANG_RESOURCE=/usr/local/include/clang-resource ;;
            esac
            unshare -rm sh -c 'mount --bind "$1" /usr/local/include && shift && "$@"' sh "$stage" "$@"
            return
        fi
    fi
    "$@"
)

# What the programs in build/ were made from: the committed files, the number of the server's build and the
# compiler, and what the programs are. If all of that is still so, there is nothing to build, also when they were
# copied here together with this mark from another folder.
mark=build/programs.built-from
made_from() {
    tree=$(git rev-parse 'HEAD^{tree}' 2>/dev/null) && [ -z "$(git status --porcelain)" ] || return 0
    echo "$tree $(scripts/server-build.sh number) $(blood --version)${BLOOD_CC:+ $BLOOD_CC}"
}
programs() { shasum -a 256 build/bloodyharness-server build/bloodyharness 2>/dev/null | cut -d' ' -f1; }
from=$(made_from)
if [ -n "$from" ] && [ -f "$mark" ] && [ "$(cat "$mark")" = "$from
$(programs)" ]; then
    echo "The programs in build/ were made from exactly these files"
    exit 0
fi
rm -f "$mark"
# Built for size, which is about as fast in what anyone can feel. See docs/architecture/client-server.md.
# With the number of this build, if everything in it is committed.
source=$(scripts/server-build.sh folder)
# On a Mac with Apple's processor exactly as scripts/build-servers.sh does it, so that Blood does the work only
# once, and the program that is tested is the one that goes to other machines.
if [ "$(uname -sm)" = "Darwin arm64" ]; then set -- env BLOOD_CPU=generic blood build packages/server --lto full --target aarch64-apple-darwin
else set -- blood build packages/server; fi
blood_build sh -c 'cd "$1" && root="$2" && shift 2 && "$root/scripts/timed.sh" server "$@" --release --opt s -o "$root/build/bloodyharness-server"' sh "$source" "$root" "$@"
blood_build scripts/timed.sh desktop blood build packages/desktop --release -o build/bloodyharness
if [ -n "$from" ] && [ "$(made_from)" = "$from" ]; then printf '%s\n%s\n' "$from" "$(programs)" >"$mark"; fi
