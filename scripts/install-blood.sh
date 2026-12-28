#!/bin/sh
# Installs Blood on GitHub's machines: the version in workspace.blood, by that version's own installer, which must be the
# file whose checksum is below. The installer checks what it downloads itself.
set -eu
cd "$(dirname "$0")/.."
version=$(sed -n 's/^ *toolchain: "\(.*\)"$/\1/p' workspace.blood)
known="0.0.25 274a4dcb8b763c0f565110f77aa764f26b1d46dd071cbed569ecf195ede8adb3"
file=$(mktemp)
trap 'rm -f "$file"' EXIT
curl -fsSL --proto '=https' -o "$file" "https://raw.githubusercontent.com/anomalyco/blood/v$version/tools/install/install.sh"
sum=$(shasum -a 256 "$file" | cut -d' ' -f1)
[ "$version $sum" = "$known" ] || { echo "install-blood: the installer of $version isn't the known one: $sum" >&2; exit 1; }
sh "$file" --version "$version"
if [ -n "${GITHUB_PATH:-}" ]; then echo "$HOME/.blood/bin" >>"$GITHUB_PATH"; fi
