#!/bin/sh
# Stops the server and the mock OpenAI server of this version. Nothing saved is lost.
here=$(cd "$(dirname "$0")" && pwd)
for program in bloodyharness-server mock-openai; do
    for id in $(pgrep -f "^$here/$program" || true); do
        kill "$id" 2>/dev/null || continue
        n=0
        while kill -0 "$id" 2>/dev/null && [ $n -lt 50 ]; do sleep 0.1; n=$((n + 1)); done
        if kill -0 "$id" 2>/dev/null; then echo "$program ($id) is still running"; fi
    done
done
exit 0
