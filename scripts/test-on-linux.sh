#!/bin/sh
# Tests the server on a Linux machine, and prints a short result to send back. Run it in a copy of this
# repository. It needs Blood (see docs/ways-of-working.md), and takes a few minutes.
#
#   scripts/test-on-linux.sh                        builds the server here and tests it
#   scripts/test-on-linux.sh PROGRAM                also tries a program that was built on a Mac, such as
#                                                   bloodyharness-server-linux-x86_64 from build/servers/
#
# Everything happens in new folders under /tmp. Your own ~/.bloodyharness and ~/.ssh aren't touched.
set -u
given=${1:-}
case $given in ''|/*) ;; *) given=$PWD/$given ;; esac
cd "$(dirname "$0")/.."
PATH="$HOME/.blood/bin:$PATH"
work=$(mktemp -d /tmp/bhl.XXXXXX) || exit 1
end_servers() { pkill -9 -f "$work/" 2>/dev/null; }
trap 'end_servers; rm -rf "$work"' EXIT
trap 'exit 1' INT TERM HUP
log=/tmp/bloodyharness-linux.log
: >"$log"
failed=0

# $1: what it is, then the command. Keeps the details in the log.
try() {
    name=$1; shift
    printf '%s\n' "" "=== $name" >>"$log"
    begun=$(date +%s)
    if "$@" >>"$log" 2>&1; then result=ok; else result=FAILED; failed=$((failed + 1)); fi
    printf '%-7s %s (%s s)\n' "$result" "$name" "$(($(date +%s) - begun))"
}

# Starts the program as a server in a new home folder, says hello and stops it.
answers() {
    home=$work/$(basename "$1").home
    mkdir -p "$home"
    cp "$1" "$home/server" && chmod 700 "$home/server" || return 1
    "$home/server" --version || return 1
    version=$(sed -n 's/^pub const VERSION: u64 = \([0-9]*\)u64$/\1/p' packages/protocol/types.blood)
    { printf '{"jsonrpc":"2.0","id":0,"method":"hello","params":{"version":%s,"client":"test"}}\n' "$version"
      printf '{"jsonrpc":"2.0","id":1,"method":"thread.list"}\n'; } |
        env -i HOME="$home" PATH=/usr/bin:/bin "$home/server" connect >"$home/answers"
    cat "$home/answers"
    grep -q '"id":1,"result"' "$home/answers" || return 1
    pkill -f "$home/server serve"
    for i in 1 2 3 4 5 6 7 8 9 10; do pgrep -f "$home/server serve" >/dev/null || return 0; sleep 0.5; done
    echo "It didn't stop."; return 1
}

echo "$(uname -srm), $(sed -n 's/^PRETTY_NAME="\(.*\)"/\1/p' /etc/os-release 2>/dev/null)"
[ -z "$given" ] || try "the program from the Mac" answers "$given"
for program in nc perl bash pgrep pkill ssh ssh-keygen /usr/sbin/sshd; do
    command -v "$program" >/dev/null 2>&1 || missing="${missing:-} $program"
done
if [ -n "${missing:-}" ]; then
    echo "Please install these first, usually with the packages openssh-server, netcat-openbsd, perl and procps:$missing"
    exit 1
fi
if ! command -v blood >/dev/null 2>&1; then
    echo "Blood isn't installed, so nothing else can be tested."
    failed=$((failed + 1))
else
    # First and alone, because it takes in changed files.
    try "checks" blood check packages/server packages/client packages/e2e
    try "stopping commands" blood test packages/tools
    try "the server" blood test packages/server packages/store packages/protocol packages/providers
    try "the app's side" blood test packages/client
    try "building the server" blood build packages/server --release --opt s -o "$work/bloodyharness-server"
    if [ -x "$work/bloodyharness-server" ]; then
        try "the built server" answers "$work/bloodyharness-server"
        try "everything together, also through SSH" env BLOODYHARNESS_SERVER="$work/bloodyharness-server" BLOOD_NO_VERDICT_CACHE=1 blood test packages/e2e --show-output --timeout 120
    fi
fi
if pgrep -fl "$work/" >>"$log"; then echo "FAILED  some programs still ran afterwards"; failed=$((failed + 1)); fi
echo
if [ $failed -eq 0 ]; then echo "PASS"; else echo "FAIL. The details are in $log"; exit 1; fi
