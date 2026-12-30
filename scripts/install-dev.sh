#!/bin/sh
# Installs the version in this checkout as your everyday app, in place of the installed one. It goes where install.sh
# puts a release, by install.sh itself, so uninstall.sh removes it and install.sh goes back to the newest release.
#
#   scripts/install-dev.sh              only if every check has passed for exactly these files. Runs them if needed
#   scripts/install-dev.sh unchecked    without the checks
#
# From there it uses your real threads and settings in ~/.bloodyharness. An older version may not understand all that
# a newer one writes there.
#
# The servers for other machines come along, since nobody publishes them for a checkout. The first time they take some
# minutes, and later only when something in them has changed.
set -eu
cd "$(dirname "$0")/.."
give_up() { echo "install-dev: $1" >&2; exit 1; }
checksum() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
case ${1:-} in '' | unchecked) ;; *) give_up "only the word unchecked can follow" ;; esac
# Without that the server has no number, and then nobody can tell which of two is newer.
[ -z "$(git status --porcelain)" ] || give_up "commit everything first"
commit=$(git rev-parse HEAD)

if [ "${1:-}" != unchecked ]; then
    subject="$(git rev-parse 'HEAD^{tree}') $(blood --version)"
    if [ "$(cat "$(git rev-parse --git-common-dir)/bloodyharness-checked" 2>/dev/null)" = "$subject" ]; then
        echo "Every check has passed for exactly this version."
    else
        mkdir -p build
        echo "Running every check. This takes some minutes."
        scripts/check.sh >build/install-check.log 2>&1 || { tail -5 build/install-check.log; give_up "nothing was installed. Details: build/install-check.log"; }
    fi
fi

mkdir -p build
echo "Building the servers for other machines, if they have changed. This may take some minutes."
if scripts/build-servers.sh changed >build/install-servers.log 2>&1; then tail -1 build/install-servers.log
else
    tail -3 build/install-servers.log
    echo "So the app comes without them. It can still put its own server on machines like this computer. Details: build/install-servers.log"
fi

work=$(mktemp -d /tmp/bh-install.XXXXXX)
trap 'rm -rf "$work"' EXIT
trap 'exit 1' INT TERM HUP
if [ "$(uname -s)" = Darwin ]; then
    file=BloodyHarness-macos-arm64.zip
    scripts/build-app.sh
    ditto -c -k --keepParent build/BloodyHarness.app "$work/$file"
else
    file=bloodyharness-linux-x86_64.tar.gz
    scripts/app-on-linux.sh
    # Without the library's headers Blood builds an app too, but one that can't open a window.
    readelf -d build/BloodyHarness/bloodyharness | grep -q 'NEEDED.*libwgpu_native' || give_up "the app was built without a window"
    cp -R build/BloodyHarness "$work/BloodyHarness"
    # install.sh writes the folder into this one.
    rm -f "$work/BloodyHarness/bloodyharness-development.desktop"
    cp scripts/app/bloodyharness.desktop "$work/BloodyHarness/"
    tar -czf "$work/$file" -C "$work" BloodyHarness
fi
[ "$(git rev-parse HEAD)" = "$commit" ] && [ -z "$(git status --porcelain)" ] || give_up "files changed meanwhile, so nothing was installed"
echo "$(checksum "$work/$file")  $file" >"$work/SHA256SUMS"
BLOODYHARNESS_VERSION='' BLOODYHARNESS_FROM="file://$work" sh install.sh
echo "This is $(build/bloodyharness-server --version), from $(git log -1 --format='%h  %s')"
