#!/system/bin/sh
# Read-only Wi-Fi capability inventory for Lenovo Y700 Gen 4 / ZUXOS.
# Does not change interface state, channels, properties, modules, or firmware.
# Run from Termux: sh collect_wifi_audit.sh
# Output: /sdcard/Download/y700-awdl-wifi-audit.txt

OUT="/sdcard/Download/y700-awdl-wifi-audit.txt"
mkdir -p /sdcard/Download 2>/dev/null
: > "$OUT" || { echo "Cannot write $OUT"; exit 1; }

section() { printf '\n\n===== %s =====\n' "$1" >> "$OUT"; }
run() {
  label="$1"; shift
  section "$label"
  "$@" >> "$OUT" 2>&1
  rc=$?
  printf '\n[exit=%s]\n' "$rc" >> "$OUT"
}
show_file() {
  label="$1"; file="$2"
  section "$label"
  if [ -r "$file" ]; then cat "$file" >> "$OUT" 2>&1; else echo "[not readable or absent] $file" >> "$OUT"; fi
}
find_limited() {
  label="$1"; root="$2"; pattern="$3"
  section "$label"
  if [ -d "$root" ]; then
    find "$root" -maxdepth 4 -iname "$pattern" -print 2>/dev/null | head -n 200 >> "$OUT"
  else echo "[directory absent] $root" >> "$OUT"; fi
}

section "COLLECTION METADATA"
echo "Collected: $(date 2>/dev/null)" >> "$OUT"
echo "Device model: $(getprop ro.product.model 2>/dev/null)" >> "$OUT"
echo "Device: $(getprop ro.product.device 2>/dev/null)" >> "$OUT"
echo "Android release: $(getprop ro.build.version.release 2>/dev/null)" >> "$OUT"
echo "Kernel: $(uname -r 2>/dev/null)" >> "$OUT"
echo "Note: review output before sharing; it may contain local network names or addresses." >> "$OUT"

run "NETWORK INTERFACES" ip -details link show
run "WIRELESS DEVICES" iw dev
run "WIRELESS PHY CAPABILITIES" iw phy
run "WIFI SERVICE STATUS" dumpsys wifi
run "WIFI CMD STATUS" cmd wifi status
run "LOADED MODULES" cat /proc/modules
run "KERNEL VERSION" uname -a

section "WLAN SYSFS AND DRIVER LINKS"
for p in /sys/class/net/wlan* /sys/class/ieee80211/phy*; do
  [ -e "$p" ] || continue
  echo "--- $p ---" >> "$OUT"
  ls -la "$p" >> "$OUT" 2>&1
  if [ -e "$p/device" ]; then
    echo "device=$(readlink -f "$p/device" 2>/dev/null)" >> "$OUT"
    echo "driver=$(readlink -f "$p/device/driver" 2>/dev/null)" >> "$OUT"
    [ -r "$p/device/uevent" ] && cat "$p/device/uevent" >> "$OUT"
  fi
done

find_limited "WIFI MODULE SYSFS" /sys/module "*wlan*"
find_limited "QUALCOMM WIFI MODULE SYSFS" /sys/module "*qca*"
find_limited "ATH MODULE SYSFS" /sys/module "*ath*"
find_limited "WIFI CONFIG FILES" /vendor/etc/wifi "*.ini"
find_limited "WIFI FIRMWARE CANDIDATES" /vendor/firmware "*wlan*"
find_limited "WIFI FIRMWARE CANDIDATES 2" /vendor/firmware "*wifi*"

section "RELEVANT SYSTEM PROPERTIES"
getprop | grep -iE 'wifi|wlan|wcn|qca|ath12|firmware|bluetooth' >> "$OUT" 2>&1

section "END"
echo "Read-only collection complete." >> "$OUT"
echo "Saved to: $OUT" >> "$OUT"
echo "No radio settings or system files were modified." >> "$OUT"
echo "Saved: $OUT"
