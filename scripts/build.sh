#!/bin/sh
# Builds both programs into build/. They must stay together: the app starts the server beside it.
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
root=$PWD
# With the number of this build, if everything in it is committed.
source=$(scripts/server-build.sh folder)
(cd "$source" && blood build packages/server --release -o "$root/build/bloodyharness-server")
blood build packages/desktop --release -o build/bloodyharness
