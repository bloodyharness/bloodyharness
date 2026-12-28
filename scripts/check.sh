#!/bin/sh
# Everything to run before merging: checks, builds both programs and runs all tests, including the
# end-to-end tests of the real server (packages/e2e). Prints PASS or FAIL last.
set -u
cd "$(dirname "$0")/.."
if [ "$(uname -s)" = Linux ]; then export BLOOD_CC="${BLOOD_CC:-$PWD/scripts/clang-on-linux}"; fi

# Short, because socket paths have a limit of about 100 bytes. Every server the end-to-end tests
# start runs from inside this folder, so its path tells them from any other server.
work=$(mktemp -d /tmp/bhe.XXXXXX) || exit 1
# Test runs in one store of Blood's wait for each other, so the end-to-end tests have their own. Always this folder,
# so that a check that was killed leaves at most one.
e2e_store=$PWD/build/e2e-store

end_servers() { pkill -9 -f "$work/" 2>/dev/null; }
memory_log=""
trap 'end_servers; [ -z "$memory_log" ] || kill "$memory_log" 2>/dev/null; rm -rf "$work" build/e2e-store' EXIT
trap 'exit 1' INT TERM HUP

timed=$PWD/scripts/timed.sh
# The traces of the tests go into build/. See docs/reference/blood-patterns.md.
mkdir -p build

# What is checked: the committed files and the compiler. Empty if something isn't committed.
subject() { [ -z "$(git status --porcelain)" ] && echo "$(git rev-parse 'HEAD^{tree}') $(blood --version)"; }
before=$(subject)

began=$(date +%s)
began_at=$(date "+%Y-%m-%d %H:%M:%S")
# Swap in use (on a Mac) and what Blood's own processes take together, in MB, every few seconds.
swap() { sysctl -n vm.swapusage 2>/dev/null | sed 's/.*used = \([0-9]*\).*/\1/' | grep . || echo 0; }
while :; do echo "$(swap) $(ps -axo rss=,comm= | awk '$2 ~ /blood$/ { sum += $1 } END { print int(sum / 1024) }')"; sleep 3; done >"$work/memory" &
memory_log=$!
failed=""
failed_tests=""
# Prints one part's output, then notes whether it failed. $1: name, $2: exit status.
report() {
    echo "== $1"
    grep -v -e '^$' -e '^()$' -e '^  pass ' "$work/$1.log"
    [ "$2" -eq 0 ] && return
    failed="$failed $1"
    failed_tests="$failed_tests$(sed -n "s/^  rerun: blood test '\(.*\)' --engine .*/  $1: \1/p" "$work/$1.log" | sed "s/'\\\\''/'/g")
"
}

# First and alone: it takes in changed files. A test run that is under way when that happens gives up
# with "superseded before execution".
"$timed" check blood check >"$work/check.log" 2>&1
report check $?
# Blood builds a test program for each folder of a package with over 512 tests. See docs/reference/blood-patterns.md.
astray=$(find packages/app -mindepth 2 -name '*_tests.blood' -not -path 'packages/app/tests/*')
[ -z "$astray" ] || printf 'Slow: tests of the app outside packages/app/tests, about 20 s more for each folder:\n%s\n' "$astray"

# Each type read with it makes the server about 6 KB larger. See docs/architecture/json.md.
"$timed" json-reading sh -c 'found=$(grep -rnE "std\.json\.decode|std\.Json\.from" packages --include="*.blood" | grep -vE "_tests\.blood:|^packages/(json|e2e)/"); [ -z "$found" ] || { printf "Read with json.decode instead of std.json.decode, see docs/architecture/json.md:\n%s\n" "$found"; exit 1; }' >"$work/json-reading.log" 2>&1
report json-reading $?

# A copy made here has all that the check just took in, and takes no space on a Mac. Every end-to-end test still
# really runs, see below. Without a copy they share the store, and only take longer.
rm -rf "$e2e_store"
# Blood keeps a store for each folder in the user's cache, and `origin` in it names the folder.
store=
for origin in "${BLOOD_CACHE_DIR:-$HOME/.cache/blood}"/v1/ws/*/origin; do
    grep -qF "\"physical_path\":\"$(pwd -P)\"" "$origin" 2>/dev/null || continue
    # Another version of Blood may have left one beside it. The newest is the one the check above has written.
    for found in "${origin%/origin}"/*/k2; do if [ -d "$found" ] && { [ -z "$store" ] || [ "$found" -nt "$store/k2" ]; }; then store=${found%/k2}; fi; done
done
if [ -z "$store" ] || { ! cp -Rc "$store" "$e2e_store" 2>/dev/null && ! cp -R --reflink=always "$store" "$e2e_store" 2>/dev/null; }; then
    rm -rf "$e2e_store"
    echo "The end-to-end tests have no store of their own"
    e2e_store=
fi

# These don't affect each other. The end-to-end tests need the build.
# But they share this computer, so a test has more than the usual 30 s. Those that measure time run alone, below.
"$timed" tests blood test --skip-tag e2e --skip-tag alone --skip-tag real --skip-tag explore --timeout 120 --slowest 30 --self-profile-trace build/tests.trace >"$work/tests.log" 2>&1 &
tests=$!
{ scripts/build.sh && "$timed" mock-harness blood build packages/mock_harness --release -o build/mock-harness; } >"$work/build.log" 2>&1
built=$?

report build $built
if [ $built -eq 0 ]; then
    # The one for Linux on Intel is about 1 MB larger: scripts/build-servers.sh shows them all.
    size=$(wc -c <build/bloodyharness-server | tr -d ' ')
    echo "size: the server for this computer has $size bytes, $(($(sed -n 's/^limit=//p' scripts/build-servers.sh) - size)) left"
    cp build/bloodyharness build/bloodyharness-server build/mock-harness "$work/"
    # Blood remembers results, but can't know that the program was built again.
    BLOODYHARNESS_APP="$work/bloodyharness" BLOODYHARNESS_SERVER="$work/bloodyharness-server" MOCK_HARNESS="$work/mock-harness" BLOOD_NO_VERDICT_CACHE=1 \
        "$timed" e2e blood test --tag e2e ${e2e_store:+--db "$e2e_store"} --show-output --timeout 120 --slowest 30 --self-profile-trace build/e2e.trace >"$work/e2e.log" 2>&1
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
awk 'NR == 1 { first = $1 } { last = $1; if ($1 > most) most = $1; if ($2 > blood) blood = $2 }
    END { print "memory: swap " first " MB before, " last " MB after, " most " MB at most. Blood at most " blood " MB at once" }' "$work/memory"
echo "time: the whole check $(($(date +%s) - began)) s"
# A failure stays one, whatever the Mac did. This only says where to look first.
slept=$(scripts/slept.sh "$began_at")
[ -z "$slept" ] || echo "$slept"
if [ -n "$failed" ]; then
    [ -z "$(echo "$failed_tests" | tr -d ' \n')" ] || { echo "Failed tests:"; echo "$failed_tests" | grep .; }
    echo "FAIL:$failed"
    exit 1
fi
# So that exactly the same needn't be checked again before it is published. See update-latest.sh.
if [ -n "$before" ] && [ "$(subject)" = "$before" ]; then echo "$before" >"$(git rev-parse --git-common-dir)/bloodyharness-checked"; fi
echo "PASS"
