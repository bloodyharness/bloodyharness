#!/bin/sh
# Builds both programs into build/. They must stay together: the app starts the server beside it.
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
root=$PWD
# Built for size, which is about as fast in what anyone can feel. See docs/architecture/client-server.md.
# With the number of this build, if everything in it is committed.
source=$(scripts/server-build.sh folder)
(cd "$source" && "$root/scripts/timed.sh" server blood build packages/server --release --opt s -o "$root/build/bloodyharness-server")
scripts/timed.sh desktop blood build packages/desktop --release -o build/bloodyharness
