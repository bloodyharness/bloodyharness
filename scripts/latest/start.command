#!/bin/sh
# Opens this tested version of bloodyharness, with the mock OpenAI server running beside it.
# Accounts and threads are kept in .bloodyharness/ in the project folder.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
cd "$here/../.."

# After an update, programs of the version before are still running. Replies in them are saved.
if [ "$(cat .bloodyharness/latest-version 2>/dev/null)" != "$(cat "$here/VERSION")" ]; then
    "$here/stop.command"
    mkdir -p .bloodyharness
    cp "$here/VERSION" .bloodyharness/latest-version
fi
if ! curl -s -o /dev/null --max-time 1 http://127.0.0.1:8123/_mock; then
    nohup "$here/mock-openai" --port 8123 >/dev/null 2>&1 &
fi
BLOODYHARNESS_DEV=1 exec "$here/bloodyharness" "$@"
