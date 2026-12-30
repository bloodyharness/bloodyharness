#!/bin/sh
# Makes pictures of every screen with pretended data, without a window on the screen, and without touching any data.
# $1: the folder for them, build/gallery if left out. GALLERY_THEME=dark, light, narrow or large (larger text) makes
# only those, and GALLERY_ONLY=words only those whose name has these words. Needs a computer that can draw. See docs/testing-by-hand.md.
set -eu
cd "$(dirname "$0")/.."
folder=${1:-$PWD/build/gallery}
mkdir -p "$folder"
export GALLERY="$folder" BLOOD_NO_VERDICT_CACHE=1
unset WAYLAND_DISPLAY DISPLAY
set -- blood test packages/desktop -k "pictures of every screen" --show-output --timeout 900
[ "$(uname -s)" = Linux ] || exec "$@"
export BLOOD_CC="${BLOOD_CC:-$PWD/scripts/clang-on-linux}"
if [ -f /usr/local/include/webgpu/wgpu.h ] || [ -f /usr/include/webgpu/wgpu.h ]; then exec "$@"; fi
# As scripts/build.sh does it.
export WGPU_PREFIX="${WGPU_PREFIX:-$HOME/.local/wgpu-native}"
stage=$(mktemp -d /tmp/bh-include.XXXXXX)
trap 'rm -rf "$stage"' EXIT
cp -R "$WGPU_PREFIX/include/." "$stage/"
unshare -rm sh -c 'mount --bind "$1" /usr/local/include && shift && "$@"' sh "$stage" "$@"
