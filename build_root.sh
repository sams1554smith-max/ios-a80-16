#!/bin/bash
# Build iOS 16 root filesystem for A80

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IPSW_DIR="$SCRIPT_DIR/ipsw"
OUT_DIR="$SCRIPT_DIR/out"
mkdir -p "$OUT_DIR"

cd "$SCRIPT_DIR"

# Check for required DMGs
for dmg in OS.dmg SystemOS.dmg AppOS.dmg; do
    if [ ! -f "$IPSW_DIR/$dmg" ]; then
        echo "Missing $IPSW_DIR/$dmg - run download_ios16.sh first"
        exit 1
    fi
done

echo "Building iOS 16 root image (16GB)..."
# Use absolute WSL path for mkiosroot.sh
MKIOSROOT="/mnt/c/Users/ooga/Claude Code/iOS 16 port for Galaxy A80/ios-sweet/tools/mkiosroot.sh"
sudo "$MKIOSROOT" \
    "$IPSW_DIR/OS.dmg" \
    "$IPSW_DIR/SystemOS.dmg" \
    "$IPSW_DIR/AppOS.dmg" \
    "$OUT_DIR/ios16-root.img" \
    16G

echo "Running fsck on root image..."
sudo fsck.hfsplus -fy "$OUT_DIR/ios16-root.img"

echo "Mounting root image for A80 tweaks..."
sudo mount -t hfsplus -o loop,force "$OUT_DIR/ios16-root.img" /mnt/iosroot

echo "Applying A80 root tweaks..."
# Copy and modify sweet-root-tweaks.py for A80
cp "/mnt/c/Users/ooga/Claude Code/iOS 16 port for Galaxy A80/ios-sweet/tools/sweet-root-tweaks.py" "$OUT_DIR/a80-root-tweaks.py"
# Modify for A80 - change identity strings
sed -i 's/xiaomi,sweet/samsung,a80/g' "$OUT_DIR/a80-root-tweaks.py"
sed -i 's/sweet/a80/g' "$OUT_DIR/a80-root-tweaks.py"
sudo python3 "$OUT_DIR/a80-root-tweaks.py" /mnt/iosroot

echo "Unmounting..."
sudo umount /mnt/iosroot

echo "Converting to sparse image..."
img2simg "$OUT_DIR/ios16-root.img" "$OUT_DIR/ios16-root.simg"

echo "Root image ready: $OUT_DIR/ios16-root.simg"
ls -la "$OUT_DIR/ios16-root.simg"
