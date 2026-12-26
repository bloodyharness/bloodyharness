#!/bin/sh
# Everything to run before merging: checks, builds both programs and runs all tests, including the
# end-to-end tests of the real server (packages/e2e). Prints PASS or FAIL last.
set -u
cd "$(dirname "$0")/.."

# Short, because socket paths have a limit of about 100 bytes. Every server the end-to-end tests
# start runs from inside this folder, so its path tells them from any other server.
work=$(mktemp -d /tmp/bhe.XXXXXX) || exit 1
end_servers() { pkill -9 -f "$work/" 2>/dev/null; }
trap 'end_servers; rm -rf "$work"' EXIT
trap 'exit 1' INT TERM HUP

timed=$PWD/scripts/timed.sh
# The traces of the tests go into build/. See docs/reference/blood-patterns.md.
mkdir -p build

# What is checked: the committed files and the compiler. Empty if something isn't committed.
subject() { [ -z "$(git status --porcelain)" ] && echo "$(git rev-parse 'HEAD^{tree}') $(blood --version)"; }
before=$(subject)

began=$(date +%s)
failed=""
# Prints one part's output, then notes whether it failed. $1: name, $2: exit status.
report() {
    echo "== $1"
    grep -v -e '^$' -e '^()$' -e '^  pass ' "$work/$1.log"
    [ "$2" -eq 0 ] || failed="$failed $1"
}

# First and alone: it takes in changed files. A test run that is under way when that happens gives up
# with "superseded before execution".
"$timed" check blood check >"$work/check.log" 2>&1
report check $?
# Blood builds a test program for each folder of a package with over 512 tests. See docs/reference/blood-patterns.md.
astray=$(find packages/app -mindepth 2 -name '*_tests.blood' -not -path 'packages/app/tests/*')
[ -z "$astray" ] || printf 'Slow: tests of the app outside packages/app/tests, about 20 s more for each folder:\n%s\n' "$astray"

# These don't affect each other. The end-to-end tests need the build.
"$timed" tests blood test --skip-tag e2e --skip-tag alone --skip-tag real --skip-tag explore --slowest 30 --self-profile-trace build/tests.trace >"$work/tests.log" 2>&1 &
tests=$!
{ scripts/build.sh && "$timed" mock-harness blood build packages/mock_harness --release -o build/mock-harness; } >"$work/build.log" 2>&1
built=$?

report build $built
if [ $built -eq 0 ]; then
    cp build/bloodyharness build/bloodyharness-server build/mock-harness "$work/"
    # Blood remembers results, but can't know that the program was built again.
    BLOODYHARNESS_APP="$work/bloodyharness" BLOODYHARNESS_SERVER="$work/bloodyharness-server" MOCK_HARNESS="$work/mock-harness" BLOOD_NO_VERDICT_CACHE=1 \
        "$timed" e2e blood test --tag e2e --show-output --timeout 120 --slowest 30 --self-profile-trace build/e2e.trace >"$work/e2e.log" 2>&1
    report e2e $?
fi
wait $tests; report tests $?
if [ $built -eq 0 ]; then
    # These measure time. Beside the tests above they would measure how busy this computer is.
    BLOODYHARNESS_SERVER="$work/bloodyharness-server" MOCK_HARNESS="$work/mock-harness" BLOOD_NO_VERDICT_CACHE=1 \
        "$timed" alone blood test --tag alone --show-output --timeout 120 --slowest 30 >"$work/alone.log" 2>&1
    report alone $?
    # Programs of others, such as OpenCode, if they are installed. They need much of the computer to start, so they
    # have it to themselves.
    BLOODYHARNESS_SERVER="$work/bloodyharness-server" MOCK_HARNESS="$work/mock-harness" BLOOD_NO_VERDICT_CACHE=1 \
        "$timed" real blood test --tag real --show-output --timeout 300 --slowest 30 >"$work/real.log" 2>&1
    report real $?
    if left=$(pgrep -fl "$work/"); then
        echo "Still running after the tests:"
        echo "$left"
        failed="$failed leftovers"
    fi
fi

echo
echo "time: the whole check $(($(date +%s) - began)) s"
if [ -n "$failed" ]; then
    echo "FAIL:$failed"
    exit 1
fi
# So that exactly the same needn't be checked again before it is published. See update-latest.sh.
if [ -n "$before" ] && [ "$(subject)" = "$before" ]; then echo "$before" >"$(git rev-parse --git-common-dir)/bloodyharness-checked"; fi
echo "PASS"
