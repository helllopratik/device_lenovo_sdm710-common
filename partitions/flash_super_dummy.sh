#!/system/bin/sh
#
# Copyright (C) 2021 The PixelExperience Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Some recoveries expose by-name links under /dev/block/by-name, others under
# /dev/block/bootdevice/by-name. Resolve a valid path first.
if [ -b /dev/block/by-name/system ]; then
    SUPER="/dev/block/by-name/system"
elif [ -b /dev/block/bootdevice/by-name/system ]; then
    SUPER="/dev/block/bootdevice/by-name/system"
else
    echo "flash_super_dummy: system block device not found"
    exit 1
fi

mkdir -p /tmp/super-mnt
FLASH_SUPER=0

# If /system mounts, we're on a stock static layout and must seed super metadata.
if mount "$SUPER" /tmp/super-mnt 2>/dev/null; then
    echo "Detected stock static /system, flashing super_dummy.img"
    umount /tmp/super-mnt
    FLASH_SUPER=1
else
    # If /system is blank (common after manual wipes), seed metadata as well.
    NONZERO_BYTES="$(dd if="$SUPER" bs=4096 count=1 2>/dev/null | tr -d '\000' | wc -c)"
    if [ "$NONZERO_BYTES" = "0" ]; then
        echo "Detected blank /system metadata area, flashing super_dummy.img"
        FLASH_SUPER=1
    else
        echo "/system not mountable but not blank; keeping existing metadata"
    fi
fi

if [ "$FLASH_SUPER" = "1" ]; then
    dd if=/tmp/super_dummy.img of="$SUPER" bs=4M conv=fsync
fi

rmdir /tmp/super-mnt 2>/dev/null
