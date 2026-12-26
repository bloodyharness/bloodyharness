#!/bin/sh
# Which build of the server this is. Machines get a new server only when this number has grown.
#
#   scripts/server-build.sh number    how many commits have changed what goes into the server, or 0 if something
#                                     in there isn't committed. The same commit always gives the same number
#   scripts/server-build.sh key       the same for exactly the same files and number, to see whether to build again
#   scripts/server-build.sh folder    prints the folder to build the server in, and puts the number in there. That is
#                                     a copy, so that no file here changes. Without a number it is this folder
set -eu
cd "$(dirname "$0")/.."

# What doesn't go into the server, and tests. The number must never get smaller, or no machine is updated until it
# has caught up. So whoever takes out something that has counted, or rewrites the history, adds as much to `more`.
more=0
set -- "${1:-}" workspace.blood scripts/build-servers.sh packages ':(exclude,glob)packages/**/*_tests.blood'
for package in app client desktop e2e system mock_openai mock_harness testkit; do set -- "$@" ":(exclude)packages/$package"; done
what=$1
shift

number() {
    if [ "$(git rev-parse --is-shallow-repository 2>/dev/null)" != false ] || [ -n "$(git status --porcelain -- "$@")" ]; then echo 0; return; fi
    # Also the commits of merged branches, so that no merge makes it smaller.
    echo $(($(git rev-list --count --full-history HEAD -- "$@") + more))
}

case $what in
    number) number "$@" ;;
    key) { number "$@"; git ls-files -s -- "$@"; } | shasum -a 256 | cut -d' ' -f1 ;;
    folder)
        n=$(number "$@")
        if [ "$n" = 0 ]; then pwd; exit 0; fi
        copy=$PWD/build/server-source
        mkdir -p "$copy"
        rm -rf "$copy/packages"
        cp -Rp packages workspace.blood package.lock "$copy/"
        file=$copy/packages/server/build_number.blood
        sed "s/^pub const BUILD: u64 = 0u64\$/pub const BUILD: u64 = ${n}u64/" packages/server/build_number.blood >"$file"
        grep -q "^pub const BUILD: u64 = ${n}u64\$" "$file" || { echo "server-build: no place for the number in build_number.blood" >&2; exit 1; }
        echo "$copy"
        ;;
    *) echo "server-build: number, key or folder" >&2; exit 2 ;;
esac
