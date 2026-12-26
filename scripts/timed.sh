#!/bin/sh
# timed.sh NAME COMMAND...   Runs the command, then says how long it took. Keeps its exit status.
name=$1
shift
from=$(date +%s)
start=$(date +%H:%M:%S)
"$@"
status=$?
echo "time: $name $(($(date +%s) - from)) s, $start to $(date +%H:%M:%S)"
exit $status
