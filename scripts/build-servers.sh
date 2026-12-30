#!/bin/sh
# Builds the server program for every system into build/servers/, with programs.json, which the app needs
# to put them on other machines. A Mac builds all of them, and Linux the two for Linux.
#
#   scripts/build-servers.sh                      all that this computer can build
#   scripts/build-servers.sh macos-arm64 ...      only these; the others are taken out of the folder. This
#                                                 computer's own must be one of them
#   scripts/build-servers.sh changed              all, but only if something in them has changed since the last time
#
# The Linux programs are static. They need musl (the C library) and a few support functions, which come from
# two packages of Alpine Linux 3.20. They are downloaded once into build/linux-parts/ and must be exactly
# the files whose checksums are below. That release no longer changes. They also need LLVM's linker,
# `ld.lld`: from BLOOD_LLVM_BIN, the PATH or an installed Rust.
set -eu
cd "$(dirname "$0")/.."
# Blood builds for processors from about 2013 on. Rented machines often have less, or don't show what they have.
export BLOOD_CPU=generic
# In bytes, for each of them. It is the user's own number: see docs/architecture/client-server.md.
# scripts/check.sh reads it from here.
limit=10000000
if [ "$(uname -s)" = Darwin ]; then all="macos-arm64 macos-x86_64 linux-x86_64 linux-arm64"; else all="linux-x86_64 linux-arm64"; fi
systems=${*:-$all}
out=$PWD/build/servers
sources=$(scripts/server-build.sh key)
if [ "${1:-}" = changed ]; then
    systems=$all
    current=$(cat build/servers.built-from 2>/dev/null || true)
    for system in $all; do grep -q "\"$system\"" "$out/programs.json" 2>/dev/null || current=; done
    if [ "$current" = "$sources" ]; then echo "build/servers/ is up to date"; exit 0; fi
fi
parts=$PWD/build/linux-parts
from=https://dl-cdn.alpinelinux.org/alpine/v3.20/main

checksum() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
give_up() { echo "build-servers: $1" >&2; exit 1; }

# $1: processor, $2: package, $3: its checksum
fetch() {
    package=$parts/$2-$1.apk
    if [ ! -f "$package" ]; then
        echo "Downloading $2 for $1"
        curl -fsSL --max-time 300 -o "$package.part" "$from/$1/$2.apk" || give_up "can't download $2"
        [ "$(checksum "$package.part")" = "$3" ] || give_up "$2 for $1 isn't the file we expect"
        mv "$package.part" "$package"
    fi
    [ "$(checksum "$package")" = "$3" ] || give_up "$package has changed. Delete it and try again"
}

# Lays out the parts where the compiler looks for them. $1: processor, then the checksums of both packages.
prepare() {
    mkdir -p "$parts"
    fetch "$1" musl-dev-1.2.5-r4 "$2"
    fetch "$1" compiler-rt-17.0.6-r1 "$3"
    root=$parts/$1
    if [ -f "$root/ready" ]; then return; fi
    # Blood looks for them next to the C library, not where GCC has them.
    support=$root/usr/lib
    mkdir -p "$support" "$root/unpacked"
    tar -xzf "$parts/musl-dev-1.2.5-r4-$1.apk" -C "$root" usr/include usr/lib 2>/dev/null
    from_llvm=usr/lib/llvm17/lib/clang/17/lib/linux
    tar -xzf "$parts/compiler-rt-17.0.6-r1-$1.apk" -C "$root/unpacked" \
        "$from_llvm/clang_rt.crtbegin-$1.o" "$from_llvm/clang_rt.crtend-$1.o" "$from_llvm/libclang_rt.builtins-$1.a" 2>/dev/null
    # The linker is told to look for these by the names that GCC gives them.
    for name in crtbegin.o crtbeginT.o crtbeginS.o; do cp "$root/unpacked/$from_llvm/clang_rt.crtbegin-$1.o" "$support/$name"; done
    for name in crtend.o crtendS.o; do cp "$root/unpacked/$from_llvm/clang_rt.crtend-$1.o" "$support/$name"; done
    cp "$root/unpacked/$from_llvm/libclang_rt.builtins-$1.a" "$support/libgcc.a"
    # Nothing here unwinds the stack, so this library is empty.
    printf '!<arch>\n' >"$support/libgcc_eh.a"
    touch "$root/ready"
}

find_linker() {
    for folder in "${BLOOD_LLVM_BIN:-}" "$(dirname "$(command -v ld.lld || echo /none/x)")" "$(rustc --print sysroot 2>/dev/null)/lib/rustlib/$(rustc -vV 2>/dev/null | sed -n 's/^host: //p')/bin/gcc-ld"; do
        if [ -x "$folder/ld.lld" ]; then echo "$folder"; return; fi
    done
    give_up "ld.lld is missing. Install LLVM's lld or Rust"
}

# Only a program for this computer can be asked for its version.
own=$(uname -sm | sed 's/^Darwin arm64$/macos-arm64/; s/^Darwin x86_64$/macos-x86_64/; s/^Linux aarch64$/linux-arm64/; s/^Linux x86_64$/linux-x86_64/')
case " $systems " in *" $own "*) ;; *) give_up "$own must be one of them, to ask for the version" ;; esac

rm -rf "$out.new"
mkdir -p "$out.new"
# All of them get the number of this build, if everything in it is committed.
# `prepare` has a `root` of its own.
project=$PWD
source=$(scripts/server-build.sh folder)
cd "$source"
entries=""
too_large=""
for system in $systems; do
    file=bloodyharness-server-$system
    echo "Building $file"
    case $system in
        macos-arm64) "$project/scripts/timed.sh" "$system" blood build packages/server --release --opt s --lto full --target aarch64-apple-darwin -o "$out.new/$file" ;;
        # Not without `--lto full`: Blood 0.0.22 splits a program into parts that Apple's assembler refuses for this system.
        macos-x86_64) "$project/scripts/timed.sh" "$system" blood build packages/server --release --opt s --lto full --target x86_64-apple-darwin -o "$out.new/$file" ;;
        linux-*)
            if [ "$system" = linux-arm64 ]; then
                processor=aarch64
                prepare aarch64 54c60103a486d0d54263289fd0bf89b490514e04b74d5228c346c78089d587e4 f07da8ac6f70405d4faac9eca82efade203724b1d49d64294d6a44e6ec6d34bb
            else
                processor=x86_64
                prepare x86_64 e9cca1709f3a740976f22cc27b825261de062d97e7de2d08c41243017c389338 1cdd0c29c50fcb8f32d5d9cad45292e9636d118ba71ebd73cb3d316cb320685a
            fi
            linker=$(find_linker)
            PATH="$linker:$PATH" BLOOD_MUSL_SYSROOT="$parts/$processor" \
                "$project/scripts/timed.sh" "$system" blood build packages/server --release --opt s --lto full --target "$processor-unknown-linux-musl" -o "$out.new/$file"
            file "$out.new/$file" | grep -q "statically linked\|static-pie linked" || give_up "$file isn't static"
            ;;
        *) give_up "there is no system called $system" ;;
    esac
    size=$(wc -c <"$out.new/$file" | tr -d ' ')
    echo "size: $file has $size bytes, $((limit - size)) left"
    [ "$size" -le "$limit" ] || too_large="$too_large
  $file has $size bytes"
    entries="$entries${entries:+,}
    {\"system\": \"$system\", \"file\": \"$file\", \"bytes\": $size, \"sha256\": \"$(checksum "$out.new/$file")\"}"
done

[ -z "$too_large" ] || give_up "over the limit of $limit bytes:$too_large"

# What they all say about themselves.
version=$("$out.new/bloodyharness-server-$own" --version)
printf '{"version": "%s", "programs": [%s\n]}\n' "$version" "$entries" >"$out.new/programs.json"

rm -rf "$out"
mv "$out.new" "$out"
cd "$project"
echo "$sources" >build/servers.built-from
echo "build/servers/ has $version for: $systems"
