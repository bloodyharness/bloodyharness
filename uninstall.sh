#!/bin/sh
# Removes BloodyHarness from where install.sh puts it. It needs no administrator.
#
#   curl -fsSL https://github.com/bloodyharness/bloodyharness/releases/latest/download/uninstall.sh | sh
#
# Your threads, settings and keys in ~/.bloodyharness are never touched. The last lines say how to delete them.
set -eu

say() { printf '%s\n' "$*"; }
give_up() { printf 'uninstall: %s\n' "$*" >&2; exit 1; }

# Everything is in functions, so that a download which breaks off runs nothing.

# $1: the full path of a program. Prints the IDs of your processes that run this very file, and no other copy of it.
running() {
    if [ "$(uname -s)" = Linux ]; then
        for process in /proc/[0-9]*; do
            program=$(readlink "$process/exe" 2>/dev/null) || continue
            # The system adds this once the file was replaced by an update.
            if [ "${program% (deleted)}" = "$1" ]; then echo "${process#/proc/}"; fi
        done
    else
        ps -xo pid=,comm= | while read -r id program; do if [ "$program" = "$1" ]; then echo "$id"; fi; done
    fi
}

# $1: the folder with both programs. Asked to stop, the server saves replies that are under way.
stop() {
    programs=$(cd -P "$1" 2>/dev/null && pwd -P) || return 0
    [ -z "$(running "$programs/bloodyharness")" ] || give_up "BloodyHarness is open. Close it and run this again"
    servers=$(running "$programs/bloodyharness-server")
    [ -n "$servers" ] || return 0
    say "Stopping the server"
    for id in $servers; do kill "$id" 2>/dev/null || true; done
    tries=0
    while [ -n "$(running "$programs/bloodyharness-server")" ]; do
        tries=$((tries + 1))
        [ "$tries" -le 10 ] || give_up "the server doesn't stop. Nothing was removed"
        sleep 1
    done
}

# $1: a file, a link or a folder of ours
remove() {
    rm -rf "$1" || give_up "can't remove all of $1"
    say "Removed $1"
    found=1
}

on_mac() {
    for folder in "${BLOODYHARNESS_FOLDER:-/Applications}" "$HOME/Applications"; do
        app=$folder/BloodyHarness.app
        [ -d "$app" ] || continue
        [ -w "$folder" ] || give_up "you can't write to $folder. Move $app to the Trash in Finder"
        stop "$app/Contents/MacOS"
        remove "$app"
    done
}

on_linux() {
    share=${XDG_DATA_HOME:-$HOME/.local/share}
    place=$share/bloodyharness
    link=$HOME/.local/bin/bloodyharness
    entry=$share/applications/bloodyharness.desktop
    if [ -e "$place/bloodyharness" ]; then
        stop "$place"
        remove "$place"
    fi
    # Another copy may have a link or an entry of the same name.
    if [ "$(readlink "$link" 2>/dev/null)" = "$place/bloodyharness" ]; then remove "$link"; fi
    if grep -qF "Exec=\"$place/bloodyharness\"" "$entry" 2>/dev/null; then remove "$entry"; fi
}

main() {
    found=
    case $(uname -s) in
        Darwin) on_mac ;;
        Linux) on_linux ;;
        *) give_up "there is only an app for macOS and Linux" ;;
    esac
    [ -n "$found" ] || say "BloodyHarness isn't where install.sh puts it, so nothing was removed"
    data=$HOME/.bloodyharness
    [ -d "$data" ] || return 0
    say "Your threads, settings and keys are still in $data. To delete them for good: rm -rf \"$data\""
    if grep -q '"data_dir": *"' "$data/config.json" 2>/dev/null; then say "You chose another folder for your threads. \"data_dir\" in $data/config.json names it"; fi
}

main "$@"
