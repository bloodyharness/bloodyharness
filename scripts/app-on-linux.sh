#!/bin/sh
# Builds the app on Linux, into build/BloodyHarness/. Says first what is missing for that, and installs nothing itself.
# Without those parts Blood builds an app too, but it can't open a window, and says so only when it is started.
#
#   scripts/app-on-linux.sh          looks, then builds
#   scripts/app-on-linux.sh check    only looks
#
# It fetches one library, wgpu-native, into build/wgpu-native/, and checks that it is the one named here.
set -eu
cd "$(dirname "$0")/.."
PATH="$HOME/.blood/bin:$PATH"
only_looks=${1:-}
release=v29.0.1.1
case $(uname -m) in
    x86_64) machine=x86_64 sum=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a ;;
    aarch64 | arm64) machine=aarch64 sum=015fcdf1dbae82e614a783cc38017e5399ae0927a889fe9b69c9b664bc61b47a ;;
    *) echo "There is no wgpu-native for $(uname -m), which draws the window."; exit 1 ;;
esac
packages= missing=
# $1: what is missing, then the packages of Ubuntu and Debian that have it.
lacks() { missing="$missing
  $1"; shift; packages="$packages $*"; }

clang=
for name in ${BLOOD_CLANG:-} clang-22 clang-21 clang-20 clang-19 clang; do
    at=$(command -v "$name" 2>/dev/null) || continue
    major=$("$at" -dumpversion 2>/dev/null | cut -d. -f1)
    if [ "${major:-0}" -ge 19 ] 2>/dev/null; then clang=$at; break; fi
done
[ -n "$clang" ] || lacks "Clang 19 or newer" clang-19
[ -n "$(command -v blood)" ] || missing="$missing
  Blood, of the version in workspace.blood"
for name in git curl unzip; do [ -n "$(command -v $name)" ] || lacks "$name" "$name"; done
[ -n "$(command -v shasum)" ] || lacks shasum perl
# $1: a header, then its package.
header() {
    printf '#include <%s>\n' "$1" | "${clang:-cc}" -std=gnu17 -fsyntax-only -I/usr/include/freetype2 -I/usr/include/harfbuzz -x c - 2>/dev/null || lacks "$1" "$2"
}
header wayland-client.h libwayland-dev
header xcb/xcb.h libxcb1-dev
header xcb/randr.h libxcb-randr0-dev
header xkbcommon/xkbcommon.h libxkbcommon-dev
header ft2build.h libfreetype-dev
header hb-ft.h libharfbuzz-dev
header fontconfig/fontconfig.h libfontconfig-dev
if [ -n "$missing" ]; then
    echo "To build the app, this is missing:$missing"
    [ -z "$packages" ] || echo "On Ubuntu and Debian:
  sudo apt install$packages"
    exit 1
fi

# What the app uses while it runs. It starts without these too, except for the first.
later=
wants() { echo "$2"; later="$later $1"; }
set -- /usr/share/vulkan/icd.d/*.json /etc/vulkan/icd.d/*.json
found=
for file; do if [ -e "$file" ]; then found=1; fi; done
[ -n "$found" ] || wants "libvulkan1 mesa-vulkan-drivers" "No Vulkan driver was found, and without one no window opens."
[ -n "$(command -v xdg-open)" ] || wants xdg-utils "Without xdg-open, links are only copied and folders don't open."
[ -n "$(command -v secret-tool)" ] || wants libsecret-tools "Without secret-tool, keys can't go into the keyring."
[ -n "$(command -v pdftoppm)" ] && [ -n "$(command -v bwrap)" ] || wants "poppler-utils bubblewrap" "Without pdftoppm and bwrap, PDFs have no pages in the app."
[ -z "$(command -v fc-list)" ] || [ -n "$(fc-list 'DejaVu Sans' 2>/dev/null)" ] || wants fonts-dejavu-core "Without DejaVu Sans, some signs are empty boxes."
[ -z "$later" ] || echo "On Ubuntu and Debian:
  sudo apt install$later"
if [ "$only_looks" = check ]; then echo "Everything to build the app is there."; exit 0; fi

here=$PWD/build/wgpu-native
mkdir -p "$here"
if [ "$(cat "$here/release" 2>/dev/null)" != "$release $machine" ]; then
    curl -fL --proto '=https' -o "$here/new.zip" "https://github.com/gfx-rs/wgpu-native/releases/download/$release/wgpu-linux-$machine-release.zip"
    echo "$sum  $here/new.zip" | shasum -a 256 -c -
    unzip -q -o "$here/new.zip" -d "$here"
    rm -f "$here/new.zip"
    echo "$release $machine" >"$here/release"
fi
# The library is found beside the program first, so that the folder can be moved.
cat >"$here/cc" <<END
#!/bin/sh
exec "$clang" -DUI_LINUX_HAS_WGPU=1 -Qunused-arguments -I"$here/include" -L"$here/lib" -Wl,-rpath,'\$ORIGIN' -Wl,-rpath,"$here/lib" "\$@"
END
chmod +x "$here/cc"
BLOOD_CC=$here/cc scripts/build-app.sh
