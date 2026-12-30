#!/bin/sh
# Builds the app to start with a double click.
#
# On a Mac: build/BloodyHarness.app, with the server program inside, and with the programs for other
# machines if scripts/build-servers.sh has made them. It is signed only for this computer, without an account.
# With APP_SERVERS=FOLDER, what is in that folder goes in instead of build/servers/. A release has only the list there.
# On Linux, start scripts/app-on-linux.sh, which calls this: build/BloodyHarness/, with both programs, an icon and a menu entry. The last line says where to put it.
#
# As long as it lies in build/, it keeps its data in .bloodyharness/ of this checkout, so it never disturbs an
# installed app. A copy anywhere else uses ~/.bloodyharness, and so does this one with BLOODYHARNESS_DEV=0.
set -eu
cd "$(dirname "$0")/.."
scripts/build.sh
servers=${APP_SERVERS:-build/servers}
version=$(build/bloodyharness-server --version | cut -d' ' -f2)
# What we ship has parts of Blood and of what it is made from, whose licences ask to come along.
toolchain=$(dirname "$(readlink -f "$(command -v blood)")")
copy_licences() {
    mkdir "$1"
    cp LICENSE "$1/BloodyHarness.txt"
    cp "$toolchain/LICENSE" "$1/Blood.txt"
    cp "$toolchain/UNICODE-LICENSE.txt" "$1/Unicode.txt"
    cp "$toolchain/THIRD-PARTY-NOTICES.md" "$1/Parts of Blood.md"
}

if [ "$(uname -s)" != Darwin ]; then
    rm -rf build/BloodyHarness.new
    mkdir build/BloodyHarness.new
    cp build/bloodyharness build/bloodyharness-server build/BloodyHarness.new/
    if [ -d "$servers" ]; then
        # Those of another version couldn't speak with this app.
        if grep -q "\"$(build/bloodyharness-server --version)\"" "$servers/programs.json"; then cp -R "$servers" build/BloodyHarness.new/servers
        else echo "$servers is of another version, so it was left out. To install servers on other machines, run scripts/build-servers.sh with the names of their systems first"; fi
    fi
    # What draws the window, see scripts/app-on-linux.sh
    if [ -f build/wgpu-native/lib/libwgpu_native.so ]; then cp build/wgpu-native/lib/libwgpu_native.so build/BloodyHarness.new/; fi
    copy_licences build/BloodyHarness.new/licences
    cp scripts/app/icon.svg build/BloodyHarness.new/bloodyharness.svg
    # Another name than the installed one's, in the file and in the menu, so that both can be there.
    sed "s|FOLDER|$PWD/build/BloodyHarness|; s|^Name=.*|& (development)|" scripts/app/bloodyharness.desktop >build/BloodyHarness.new/bloodyharness-development.desktop
    rm -rf build/BloodyHarness
    mv build/BloodyHarness.new build/BloodyHarness
    echo "For the menu, copy build/BloodyHarness/bloodyharness-development.desktop to ~/.local/share/applications/"
    exit 0
fi

rm -rf build/BloodyHarness.app.new
inside=build/BloodyHarness.app.new/Contents
mkdir -p "$inside/MacOS" "$inside/Resources/icon.iconset"
cp build/bloodyharness build/bloodyharness-server "$inside/MacOS/"
copy_licences "$inside/Resources/licences"
sed "s|VERSION|$version|" scripts/app/Info.plist >"$inside/Info.plist"
if [ -d "$servers" ]; then
    # They run on other machines and speak with this app, so they must be of the same version.
    if grep -q "\"$(build/bloodyharness-server --version)\"" "$servers/programs.json"; then cp -R "$servers" "$inside/Resources/servers"
    else echo "$servers is of another version, so it was left out. Run scripts/build-servers.sh"; fi
fi

clang -fobjc-arc scripts/app/draw-icon.m -framework AppKit -o build/draw-icon
for size in 16 32 128 256 512; do
    build/draw-icon scripts/app/icon.svg $size "$inside/Resources/icon.iconset/icon_${size}x$size.png"
    build/draw-icon scripts/app/icon.svg $((size * 2)) "$inside/Resources/icon.iconset/icon_${size}x$size@2x.png"
done
iconutil -c icns "$inside/Resources/icon.iconset" -o "$inside/Resources/icon.icns"
rm -rf build/BloodyHarness.app.new/Contents/Resources/icon.iconset

# "-" stands for no account. The server first, since the app's signature covers it.
codesign --force -s - --identifier io.github.bloodyharness.server "$inside/MacOS/bloodyharness-server" 2>/dev/null
codesign --force -s - build/BloodyHarness.app.new 2>/dev/null
codesign --verify --strict --deep build/BloodyHarness.app.new
# A copy that is open keeps running: only its name goes.
rm -rf build/BloodyHarness.app.old
if [ -d build/BloodyHarness.app ]; then mv build/BloodyHarness.app build/BloodyHarness.app.old; fi
mv build/BloodyHarness.app.new build/BloodyHarness.app
rm -rf build/BloodyHarness.app.old
echo "build/BloodyHarness.app is version $version"
