#!/bin/sh
# Builds both programs into build/. They must stay together: the app starts the server beside it.
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
root=$PWD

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
(cd "$source" && "$root/scripts/timed.sh" server "$@" --release --opt s -o "$root/build/bloodyharness-server")
scripts/timed.sh desktop blood build packages/desktop --release -o build/bloodyharness
if [ -n "$from" ] && [ "$(made_from)" = "$from" ]; then printf '%s\n%s\n' "$from" "$(programs)" >"$mark"; fi
