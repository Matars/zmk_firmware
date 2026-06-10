#!/usr/bin/env bash
set -euo pipefail

DEV="${1:-/dev/sdb}"
MOUNT_POINT="/mnt/nicenano"
UF2="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/build/test30-row23swap/zephyr/zmk.uf2"

if [[ ! -b "$DEV" ]]; then
  echo "Block device not found: $DEV" >&2
  exit 1
fi

if [[ ! -f "$UF2" ]]; then
  echo "UF2 not found: $UF2" >&2
  exit 1
fi

mkdir -p "$MOUNT_POINT"

if mountpoint -q "$MOUNT_POINT"; then
  umount "$MOUNT_POINT"
fi

mount -t vfat -o rw,uid="${SUDO_UID:-0}",gid="${SUDO_GID:-0}" "$DEV" "$MOUNT_POINT"
cp "$UF2" "$MOUNT_POINT/"
sync

echo "Flashed $UF2 to $DEV via $MOUNT_POINT"
