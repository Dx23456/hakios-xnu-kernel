#!/system/bin/sh
# Read-only HakiOS GSI compatibility report for Xiaomi 12 Lite (taoyao).
# This script does not flash, mount, install, reboot, or change device settings.
set +e

section() { echo; echo "===== $* ====="; }
prop() { v="$(getprop "$1" 2>/dev/null)"; [ -n "$v" ] && echo "$1=$v" || echo "$1=(empty)"; }

section DEVICE
prop ro.product.device
prop ro.product.vendor.device
prop ro.product.model
prop ro.product.cpu.abi
prop ro.build.version.release
prop ro.build.version.sdk
prop ro.vendor.build.version.release
prop ro.vendor.build.version.sdk
prop ro.vendor.build.fingerprint
prop ro.build.fingerprint

section KERNEL_AND_CPU
uname -a
echo "LONG_BIT=$(getconf LONG_BIT 2>/dev/null)"
grep -m1 -E '^(CPU architecture|Features|model name|Hardware)' /proc/cpuinfo 2>/dev/null
echo "--- CPU feature lines ---"
grep '^Features' /proc/cpuinfo 2>/dev/null | head -8
echo "--- device tree model/compatibles ---"
tr '\000' ' ' </proc/device-tree/model 2>/dev/null; echo
tr '\000' ' ' </proc/device-tree/compatible 2>/dev/null; echo

section PARTITIONS_AND_DSU
prop ro.boot.slot_suffix
prop ro.boot.dynamic_partitions
prop ro.boot.dynamic_partitions_retrofit
prop ro.virtual_ab.enabled
prop ro.boot.super_partition
prop ro.boot.boot_devices
prop ro.boot.hardware
echo "--- metadata/data mounts ---"
grep -E ' /data | /metadata ' /proc/mounts 2>/dev/null
echo "--- DSU-related properties ---"
getprop 2>/dev/null | grep -iE 'dsu|dynamic.system|dynamic_partitions' | head -80
echo "--- DSU service/binaries ---"
command -v gsid
ls -l /system/bin/gsid /system/bin/dsu* 2>/dev/null

section FREE_SPACE
df -Pk /data /metadata 2>&1
echo "HakiOS upstream asks for at least 27 GB free; verify the available KiB above."

section BLOCK_DEVICES_READ_ONLY
ls -l /dev/block/by-name 2>/dev/null | head -100
ls -l /dev/block/mapper 2>/dev/null | head -100

section END
echo "Read-only report complete. No partitions were written and no DSU session was started."
