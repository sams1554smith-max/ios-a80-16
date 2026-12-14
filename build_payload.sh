#!/bin/bash
# Build A80 boot payload (kernel + ADT + boot args)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="$SCRIPT_DIR/out"
mkdir -p "$OUT_DIR"

cd "$SCRIPT_DIR"

# Check for kernel
KERNEL="$OUT_DIR/kernel.development.a80"
if [ ! -f "$KERNEL" ]; then
    echo "Kernel not found at $KERNEL"
    echo "Build XNU first with: gh workflow run xnu.yml -R YOUR_FORK/ios-sweet (with A80 config)"
    echo "Or download from GitHub Actions artifacts"
    exit 1
fi

echo "Building ADT for A80 (highmem)..."
python3 "$SCRIPT_DIR/mkadt_a80.py" "$OUT_DIR/a80.adt" --highmem

echo "Building payload..."
python3 "$SCRIPT_DIR/../ios-sweet/tools/mkpayload.py" \
    "$KERNEL" \
    "$OUT_DIR/a80.adt" \
    "$OUT_DIR/payload.bin" \
    --cmdline 'debug=0xc serial=3 cpus=6 keepsyms=1 -enable_kprintf_spam -noprogress rd=ufsroot0 unentitled_ios_sim_launch=1 ignition_level=1 wdt_test=no_user_checkin ufsrw=1 rootrw=1 launchd_unsecure_cache=1 wdt=-1 a80fb_noconsole=1 a80fb_hz=30'

echo "Building boot image..."
"$SCRIPT_DIR/../ios-sweet/shim/build.sh" "$OUT_DIR/payload.bin"

echo "Boot image ready: $OUT_DIR/shim-boot.img"
ls -la "$OUT_DIR/shim-boot.img"
