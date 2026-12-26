#!/bin/sh
# Pretends to be `ssh` for the tests: runs $FAKE_SCRIPT in $FAKE_DIR, with what would run on the other
# machine in $last and its name in $host. One file for all, because macOS checks every new program the first time it runs.
if [ "$1" = -V ]; then echo "OpenSSH_10.2p1, pretend" >&2; exit 0; fi
for word; do host=$last; last=$word; done
cd "$FAKE_DIR" || exit 1
echo x >>starts
eval "$FAKE_SCRIPT"
