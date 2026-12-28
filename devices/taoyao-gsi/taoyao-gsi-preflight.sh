#!/system/bin/sh
# Read-only HakiOS GSI preflight for Xiaomi 12 Lite (taoyao).
# Run from a rooted MT Manager terminal: su -c sh /sdcard/taoyao-gsi-preflight.sh
set +e
section() { echo; echo "===== $1 ====="; }
prop() { printf '%-34s %s\n' "$1" "$(getprop "$1")"; }
section "DEVICE"
prop ro.product.model
prop ro.product.device
prop ro.product.vendor.device
prop ro.build.version.release
prop ro.build.version.sdk
prop ro.vendor.build.version.sdk
prop ro.vendor.build.version.release
prop ro.boot.verifiedbootstate
prop ro.boot.flash.locked
prop ro.gsid.image_running
prop ro.crypto.state

section "KERNEL AND CPU"
uname -a
echo "machine=$(uname -m)"
echo "page_size=$(getconf PAGESIZE 2>/dev/null)"
grep -m1 '^Features' /proc/cpuinfo
echo "pointer_auth_feature=$(grep -qw paca /proc/cpuinfo && echo yes || echo no)"
echo "arm_lse_atomics=$(grep -qw atomics /proc/cpuinfo && echo yes || echo no)"

section "MOUNTS"
grep -E ' /data | /metadata ' /proc/self/mountinfo
echo "data_mount_is_device_mapper:"
awk '$5=="/data" {print $3}' /proc/self/mountinfo | while read dev; do
  [ -e "/sys/dev/block/$dev/dm" ] && echo yes || echo no
done
echo "metadata_mounted=$(grep -q ' /metadata ' /proc/self/mountinfo && echo yes || echo no)"
echo "userdata_block=$( [ -e /dev/block/by-name/userdata ] && echo yes || echo no )"

section "SPACE"
df -k /data 2>/dev/null
echo "free_bytes=$(df -k /data 2>/dev/null | awk 'NR==2 {print $4*1024}')"
echo "free_gb=$(df -k /data 2>/dev/null | awk 'NR==2 {printf "%.2f", $4/1048576}')"

section "DSU AND PLATFORM"
getprop | grep -iE '(^|\[)(gsid|dynamic|virtual_ab|metadata|treble|vendor\.build\.version\.sdk)' | head -80
cmd gsi status 2>&1
echo "battery_percent=$(cat /sys/class/power_supply/battery/capacity 2>/dev/null)"
echo "battery_status=$(cat /sys/class/power_supply/battery/status 2>/dev/null)"
echo "gpu=$(cat /sys/class/kgsl/kgsl-3d0/gpu_model 2>/dev/null)"
echo
echo "END - read-only checks only; no partitions or settings were changed."
