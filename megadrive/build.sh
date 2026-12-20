#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
ZIG="${ZIG:-zig}"
OUT="../builds/Tibares-e-Tormentas-MegaDrive.bin"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
python3 fontgen.py
"$ZIG" cc -target m68k-freestanding-none -ffreestanding -fno-builtin -fno-pic -fno-unwind-tables -fno-asynchronous-unwind-tables -fno-sanitize=all -g0 -O0 -S -emit-llvm main.c -o "$TMP/main.ll"
python3 emit_llvm.py "$TMP/main.ll" "$TMP/main.o"
mkdir -p ../builds
python3 link_rom.py "$TMP/main.o" "$OUT"
