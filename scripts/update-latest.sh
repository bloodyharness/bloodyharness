#!/bin/sh
# Puts the current version into build/latest/, for testing by hand, if every check passes.
# Otherwise the version already there stays. Nothing else writes to that folder.
set -eu
cd "$(dirname "$0")/.."
if [ "$(git branch --show-current)" != main ] || [ -n "$(git status --porcelain)" ]; then
    echo "Only for main, with everything committed."
    exit 1
fi
log=build/latest-check.log
mkdir -p build
# Files and compiler exactly as in the last whole check that passed, in whichever worktree that was.
subject="$(git rev-parse 'HEAD^{tree}') $(blood --version)"
if [ "$(cat "$(git rev-parse --git-common-dir)/bloodyharness-checked" 2>/dev/null)" = "$subject" ]; then
    echo "Every check has passed for exactly this version."
    if ! scripts/build.sh >"$log" 2>&1; then
        tail -5 "$log"
        echo "build/latest/ was not changed. Details: $log"
        exit 1
    fi
else
    echo "Running every check. This takes some minutes."
    if ! scripts/check.sh >"$log" 2>&1; then
        tail -5 "$log"
        echo "build/latest/ was not changed. Details: $log"
        exit 1
    fi
fi
blood build packages/mock_openai --release -o build/mock-openai >/dev/null
blood build packages/mock_harness --release -o build/mock-harness >/dev/null

# The server programs that the app puts on other machines. They are only built again when something in
# them has changed.
sources=$(git ls-files -s packages scripts/build-servers.sh | grep -v -E 'packages/(app|client|desktop|e2e|system|mock_openai|mock_harness|testkit)/' | shasum -a 256 | cut -d' ' -f1)
if [ "$(cat build/servers.built-from 2>/dev/null)" != "$sources" ] || [ ! -f build/servers/programs.json ]; then
    if ! scripts/build-servers.sh >"$log" 2>&1; then
        tail -5 "$log"
        echo "build/latest/ was not changed. Details: $log"
        exit 1
    fi
    echo "$sources" >build/servers.built-from
fi

rm -rf build/latest.new
mkdir build/latest.new
cp build/bloodyharness build/bloodyharness-server build/mock-openai build/mock-harness scripts/latest/*.command build/latest.new/
cp -R build/servers build/latest.new/servers
git log -1 --format='%h  %cd  %s' --date=format:'%Y-%m-%d %H:%M' >build/latest.new/VERSION
# Programs that are open keep running: only their names go.
rm -rf build/latest.old
if [ -d build/latest ]; then mv build/latest build/latest.old; fi
mv build/latest.new build/latest
rm -rf build/latest.old
echo "build/latest/ is now $(cat build/latest/VERSION)"

# The first time, adds accounts that use the mock server. Your own are never touched.
if [ -d .bloodyharness/data/providers ]; then exit 0; fi
version=$(sed -n 's/^pub const VERSION: u64 = \([0-9]*\)u64$/\1/p' packages/protocol/types.blood)
ask() {
    { printf '{"jsonrpc":"2.0","id":1,"method":"hello","params":{"version":%s,"client":"setup"}}\n' "$version"; cat; } |
        BLOODYHARNESS_DEV=1 "$PWD/build/latest/bloodyharness-server" connect
}
"$PWD/build/latest/mock-openai" --port 8123 >/dev/null 2>&1 &
trap '"$PWD/build/latest/stop.command"' EXIT
sleep 1
add_account() {
    id=$(printf '{"jsonrpc":"2.0","id":2,"method":"account.save","params":{"account":{"label":"%s","api":"Custom","base_url":"http://127.0.0.1:8123/v1"}}}\n' "$1" |
        ask | sed -n 's/.*"account":{"id":"\([^"]*\)".*/\1/p' | head -1)
    [ -n "$id" ] || { echo "Could not add the account $1"; exit 1; }
    printf '{"jsonrpc":"2.0","id":2,"method":"account.set_key","params":{"account_id":"%s","key":"%s"}}\n' "$id" "$2" | ask >/dev/null
    printf '{"jsonrpc":"2.0","id":2,"method":"account.sync_models","params":{"account_id":"%s"}}\n' "$id" | ask >/dev/null
}
add_account "Mock" sk-mock-ok
add_account "Mock without credit" sk-mock-no-quota
echo "Added two accounts that use the mock OpenAI server"
