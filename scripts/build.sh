#!/bin/sh
# Builds both programs into build/. They must stay together: the app starts the server beside it.
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
blood build packages/server --release -o build/bloodyharness-server
blood build packages/desktop --release -o build/bloodyharness
