#!/bin/sh
# Clicks every control of every screen in a pretend window, and says which are covered or lose the keyboard.
# For changes to many screens. scripts/check.sh does a short version of it. See docs/phases/every-control.md.
set -u
cd "$(dirname "$0")/.."
mkdir -p build
log=$PWD/build/every-control.log
# Blood remembers results, but not that these were skipped before.
EVERY_CONTROL=1 BLOOD_NO_VERDICT_CACHE=1 scripts/timed.sh every-control \
    blood test packages/app --tag explore --release --show-output "$@" >"$log" 2>&1
status=$?
grep -E "trails in|NOT EVERYTHING|^failed|^refused|^error|timed out| is (half )?covered by |nothing has the keyboard|listed=|^time:" "$log"
echo "Clicks after which nothing changed, and all details: $log"
if [ $status -eq 0 ] && grep -q "trails in" "$log"; then echo PASS; else echo FAIL; exit 1; fi
