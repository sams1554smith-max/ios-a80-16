#!/bin/bash
# Build script for A80 shim

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="$SCRIPT_DIR/out"
mkdir -p "$OUT_DIR"

# Compile shim objects
echo "Compiling shim..."
aarch64-linux-gnu-gcc -nostdlib -ffreestanding -O2 -mcpu=cortex-a76 \
    -I"$SCRIPT_DIR/../ios-sweet/shim" \
    -c "$SCRIPT_DIR/../ios-sweet/shim/start.S" -o "$OUT_DIR/start.o"

aarch64-linux-gnu-gcc -nostdlib -ffreestanding -O2 -mcpu=cortex-a76 \
    -I"$SCRIPT_DIR/../ios-sweet/shim" \
    -c "$SCRIPT_DIR/../ios-sweet/shim/console.c" -o "$OUT_DIR/console.o"

aarch64-linux-gnu-gcc -nostdlib -ffreestanding -O2 -mcpu=cortex-a76 \
    -I"$SCRIPT_DIR/../ios-sweet/shim" \
    -c "$SCRIPT_DIR/../ios-sweet/shim/mmu.c" -o "$OUT_DIR/mmu.o"

aarch64-linux-gnu-gcc -nostdlib -ffreestanding -O2 -mcpu=cortex-a76 \
    -I"$SCRIPT_DIR/../ios-sweet/shim" \
    -c "$SCRIPT_DIR/../ios-sweet/shim/loader.c" -o "$OUT_DIR/loader.o"

aarch64-linux-gnu-gcc -nostdlib -ffreestanding -O2 -mcpu=cortex-a76 \
    -I"$SCRIPT_DIR/../ios-sweet/shim" \
    -c "$SCRIPT_DIR/../ios-sweet/shim/ufs.c" -o "$OUT_DIR/ufs.o"

aarch64-linux-gnu-gcc -nostdlib -ffreestanding -O2 -mcpu=cortex-a76 \
    -I"$SCRIPT_DIR/../ios-sweet/shim" \
    -c "$SCRIPT_DIR/shim_a80.c" -o "$OUT_DIR/shim_a80.o"

# Link
echo "Linking..."
aarch64-linux-gnu-ld -T "$SCRIPT_DIR/../ios-sweet/shim/shim.ld" \
    "$OUT_DIR/start.o" "$OUT_DIR/console.o" "$OUT_DIR/mmu.o" \
    "$OUT_DIR/loader.o" "$OUT_DIR/ufs.o" "$OUT_DIR/shim_a80.o" \
    -o "$OUT_DIR/shim_a80.elf"

# Create binary
aarch64-linux-gnu-objcopy -O binary "$OUT_DIR/shim_a80.elf" "$OUT_DIR/shim_a80.bin"

echo "Shim binary: $OUT_DIR/shim_a80.bin"
ls -la "$OUT_DIR/shim_a80.bin"
