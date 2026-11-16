#!/bin/bash
# Build the guest aarch64 VDSO ELF. Split compile/link because Homebrew
# clang's driver rejects -fuse-ld=lld on this toolchain; link with ld.lld directly.
# Usage: build_vdso.sh <clang> <ld.lld> <vdso.S> <vdso.c> <vdso.lds> <output> [extra cflags...]
set -e
cc="$1"; ld="$2"; src_s="$3"; src_c="$4"; lds="$5"; out="$6"; shift 6
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
"$cc" -target aarch64-linux-gnu -c "$src_s" -o "$dir/vdso.S.o" -fPIC -ffreestanding "$@"
"$cc" -target aarch64-linux-gnu -c "$src_c" -o "$dir/vdso.c.o" -fPIC -ffreestanding "$@"
"$ld" -o "$out" "$dir/vdso.S.o" "$dir/vdso.c.o" -T "$lds" --hash-style=sysv -shared
