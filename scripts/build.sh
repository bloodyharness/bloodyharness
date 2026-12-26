#!/bin/sh
# Builds both programs into build/. They must stay together: the app starts the server beside it.
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
root=$PWD
# Built for size, which is about as fast in what anyone can feel. See docs/architecture/client-server.md.
# With the number of this build, if everything in it is committed.
source=$(scripts/server-build.sh folder)
# On a Mac with Apple's processor exactly as scripts/build-servers.sh does it, so that Blood does the work only
# once, and the program that is tested is the one that goes to other machines.
if [ "$(uname -sm)" = "Darwin arm64" ]; then set -- env BLOOD_CPU=generic blood build packages/server --target aarch64-apple-darwin
else set -- blood build packages/server; fi
(cd "$source" && "$root/scripts/timed.sh" server "$@" --release --opt s -o "$root/build/bloodyharness-server")
scripts/timed.sh desktop blood build packages/desktop --release -o build/bloodyharness
