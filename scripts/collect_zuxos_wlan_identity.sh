#!/system/bin/sh
# Narrow, read-only identity probe for the CURRENT ZUXOS WLAN stack.
# Run from Termux: su -c 'sh /sdcard/Download/collect_zuxos_wlan_identity.sh'
# Writes only a report to shared storage. Never changes radio/module/firmware state.

OUT="/sdcard/Download/y700-zuxos-wlan-identity.txt"
umask 077
mkdir -p /sdcard/Download 2>/dev/null
: > "$OUT" || { echo "Cannot write $OUT"; exit 1; }

section() { printf '\n\n===== %s =====\n' "$1" >> "$OUT"; }
prop() {
  key="$1"
  value="$(getprop "$key" 2>/dev/null)"
  [ -n "$value" ] || value="[unset]"
  printf '%s=%s\n' "$key" "$value" >> "$OUT"
}
hash_file() {
  f="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$f" 2>/dev/null
  else
    echo "[sha256sum unavailable] $f"
  fi
}

section "BUILD IDENTITY"
echo "Collected: $(date 2>/dev/null)" >> "$OUT"
prop ro.product.model
prop ro.product.device
prop ro.product.name
prop ro.build.fingerprint
prop ro.build.version.incremental
prop ro.build.version.release
prop ro.boot.vendor.qspa.wlan
prop ro.product.oplus.wlan.ko
echo "kernel=$(uname -r 2>/dev/null)" >> "$OUT"
echo "arch=$(uname -m 2>/dev/null)" >> "$OUT"

section "LOADED WLAN-RELATED MODULES"
if [ -r /proc/modules ]; then
  grep -iE '(^|_)(qca|wlan|cnss|ath)' /proc/modules >> "$OUT" 2>&1
else
  echo "[/proc/modules unreadable]" >> "$OUT"
fi
for d in /sys/module/*; do
  [ -d "$d" ] || continue
  n="${d##*/}"
  case "$n" in
    *wlan*|*WLAN*|*qca*|*QCA*|*cnss*|*CNSS*|*ath*)
      echo "--- $d ---" >> "$OUT"
      for a in version srcversion taint; do
        [ -r "$d/$a" ] && echo "$a=$(cat "$d/$a" 2>/dev/null)" >> "$OUT"
      done
      ;;
  esac
done

section "WLAN INTERFACE DRIVER BINDING"
for p in /sys/class/net/wlan*; do
  [ -e "$p" ] || continue
  echo "interface=${p##*/}" >> "$OUT"
  if [ -e "$p/device" ]; then
    echo "device_path=$(readlink -f "$p/device" 2>/dev/null)" >> "$OUT"
    echo "driver_path=$(readlink -f "$p/device/driver" 2>/dev/null)" >> "$OUT"
    if [ -r "$p/device/uevent" ]; then
      grep -E '^(DRIVER|MODALIAS|PCI_ID|PCI_CLASS|PCI_SLOT_NAME)=' "$p/device/uevent" >> "$OUT" 2>&1
    fi
  fi
done

section "QUALCOMM PCI DEVICE IDENTITY"
found_pci=0
for p in /sys/bus/pci/devices/*; do
  [ -d "$p" ] || continue
  vendor="$(cat "$p/vendor" 2>/dev/null)"
  [ "$vendor" = "0x17cb" ] || continue
  found_pci=1
  echo "device=${p##*/}" >> "$OUT"
  echo "vendor=$vendor device_id=$(cat "$p/device" 2>/dev/null) class=$(cat "$p/class" 2>/dev/null)" >> "$OUT"
  [ -r "$p/modalias" ] && echo "modalias=$(cat "$p/modalias" 2>/dev/null)" >> "$OUT"
  echo "driver=$(readlink -f "$p/driver" 2>/dev/null)" >> "$OUT"
done
[ "$found_pci" -eq 1 ] || echo "[no Qualcomm PCI device exposed under /sys/bus/pci/devices]" >> "$OUT"

section "INSTALLED WLAN KERNEL MODULE FILES"
for root in /vendor/lib/modules /vendor_dlkm/lib/modules /system_dlkm/lib/modules /odm/lib/modules; do
  [ -d "$root" ] || continue
  find "$root" -maxdepth 4 -type f \( -iname '*wlan*.ko' -o -iname '*qca*.ko' \) -print 2>/dev/null
done >> "$OUT"
for root in /vendor/lib/modules /vendor_dlkm/lib/modules /system_dlkm/lib/modules /odm/lib/modules; do
  [ -d "$root" ] || continue
  find "$root" -maxdepth 4 -type f \( -iname '*wlan*.ko' -o -iname '*qca*.ko' \) -print 2>/dev/null |
  while IFS= read -r f; do
    echo "--- module metadata: $f ---"
    hash_file "$f"
    if command -v strings >/dev/null 2>&1; then
      strings "$f" 2>/dev/null | grep -iE 'QWLAN_VERSIONSTR|QWLAN_VERSION|WLAN.*[0-9]+\.[0-9]+\.[0-9]+' | head -n 20
    fi
  done >> "$OUT"
done

section "FIRMWARE ASSET IDENTITIES"
for root in /vendor/firmware_mnt/image /vendor/firmware /vendor/firmware_mnt; do
  [ -d "$root" ] || continue
  find "$root" -maxdepth 4 -type f \( -name 'amss20.bin' -o -name 'phy_ucode20.elf' -o -name 'aux_ucode20.elf' -o -name 'bdwlan*' -o -name 'regdb.bin' \) -print 2>/dev/null
done >> "$OUT"
for root in /vendor/firmware_mnt/image /vendor/firmware /vendor/firmware_mnt; do
  [ -d "$root" ] || continue
  find "$root" -maxdepth 4 -type f \( -name 'amss20.bin' -o -name 'phy_ucode20.elf' -o -name 'aux_ucode20.elf' -o -name 'bdwlan*' -o -name 'regdb.bin' \) -print 2>/dev/null |
  while IFS= read -r f; do
    echo "--- firmware hash: $f ---"
    hash_file "$f"
  done >> "$OUT"
done

section "END"
echo "Read-only identity collection complete." >> "$OUT"
echo "No interface, channel, module, firmware, or partition state was changed." >> "$OUT"
chmod 644 "$OUT" 2>/dev/null
echo "Saved: $OUT"
