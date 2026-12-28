#!/bin/sh
# Installs BloodyHarness, or updates it, from the files of a release on GitHub. It compiles nothing and needs no administrator.
#
#   curl -fsSL https://github.com/bloodyharness/bloodyharness/releases/latest/download/install.sh | sh
#
# BLOODYHARNESS_VERSION=0.1.0 takes that version instead of the newest. Your threads and settings in ~/.bloodyharness
# are never touched. To remove the app, delete what the last lines name.
set -eu

say() { printf '%s\n' "$*"; }
give_up() { printf 'install: %s\n' "$*" >&2; exit 1; }
checksum() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }

# Everything is in functions, so that a download which breaks off runs nothing.
fetch() {
    # Another address is only for tests, and may be a folder.
    if [ -n "${BLOODYHARNESS_FROM:-}" ]; then curl -fsSL -o "$work/$1" "$from/$1" || give_up "can't get $from/$1"
    else curl -fL --proto '=https' --tlsv1.2 --progress-bar -o "$work/$1" "$from/$1" || give_up "can't download $from/$1"; fi
}

on_mac() {
    [ "$(uname -m)" = arm64 ] || give_up "there is only an app for Macs with Apple silicon so far"
    [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 15 ] || give_up "macOS 15 or newer is needed"
    get BloodyHarness-macos-arm64.zip
    folder=${BLOODYHARNESS_FOLDER:-/Applications}
    if [ ! -w "$folder" ]; then folder=$HOME/Applications; mkdir -p "$folder"; fi
    ditto -x -k "$work/$file" "$work/new"
    [ -x "$work/new/BloodyHarness.app/Contents/MacOS/bloodyharness" ] || give_up "$file isn't what we expect"
    codesign --verify --strict --deep "$work/new/BloodyHarness.app" || give_up "the app in $file is damaged"
    put "$work/new/BloodyHarness.app" "$folder/BloodyHarness.app"
    say "Installed $folder/BloodyHarness.app"
}

on_linux() {
    [ "$(uname -m)" = x86_64 ] || give_up "there is only an app for x86-64 so far"
    get bloodyharness-linux-x86_64.tar.gz
    share=${XDG_DATA_HOME:-$HOME/.local/share}
    mkdir -p "$work/new" "$share/applications" "$HOME/.local/bin"
    tar -xzf "$work/$file" -C "$work/new"
    [ -x "$work/new/BloodyHarness/bloodyharness" ] || give_up "$file isn't what we expect"
    put "$work/new/BloodyHarness" "$share/bloodyharness"
    ln -sf "$share/bloodyharness/bloodyharness" "$HOME/.local/bin/bloodyharness"
    sed "s|FOLDER|$share/bloodyharness|" "$share/bloodyharness/bloodyharness.desktop" >"$share/applications/bloodyharness.desktop"
    say "Installed $share/bloodyharness, with a menu entry and $HOME/.local/bin/bloodyharness"
    set -- /usr/share/vulkan/icd.d/*.json /etc/vulkan/icd.d/*.json
    for driver; do if [ -e "$driver" ]; then return; fi; done
    say "No Vulkan driver was found, and without one no window opens. Install the one for your graphics card, such as vulkan-radeon, vulkan-intel or nvidia-utils on Arch, or mesa-vulkan-drivers on Ubuntu"
}

# $1: a file of the release. Sets `file`.
get() {
    file=$1
    say "Downloading $file from $from"
    fetch SHA256SUMS
    fetch "$file"
    wanted=$(awk -v f="$file" '$2 == f { print $1 }' "$work/SHA256SUMS")
    [ -n "$wanted" ] && [ "$(checksum "$work/$file")" = "$wanted" ] || give_up "$file isn't the file that was released"
}

# $1: new, $2: its place. A copy that is open keeps running, and the old one comes back if the new one can't be put there.
put() {
    rm -rf "$2.old"
    if [ -e "$2" ]; then mv "$2" "$2.old"; again=1; else again=; fi
    if ! mv "$1" "$2"; then
        rm -rf "$2"
        if [ -n "$again" ]; then mv "$2.old" "$2"; fi
        give_up "can't write to $2"
    fi
    rm -rf "$2.old"
    if [ -n "$again" ]; then say "If BloodyHarness is open, start it again to use the new version"; fi
}

main() {
    command -v curl >/dev/null 2>&1 || give_up "curl is needed"
    pages=https://github.com/bloodyharness/bloodyharness/releases
    if [ -n "${BLOODYHARNESS_VERSION:-}" ]; then from=$pages/download/v${BLOODYHARNESS_VERSION#v}; else from=$pages/latest/download; fi
    from=${BLOODYHARNESS_FROM:-$from}
    work=$(mktemp -d "${TMPDIR:-/tmp}/bloodyharness.XXXXXX")
    trap 'rm -rf "$work"' EXIT
    trap 'exit 1' INT TERM HUP
    case $(uname -s) in
        Darwin) on_mac ;;
        Linux) on_linux ;;
        *) give_up "there is only an app for macOS and Linux" ;;
    esac
}

main "$@"
