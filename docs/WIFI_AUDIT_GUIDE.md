# TB322FC ZUXOS Wi-Fi audit

## Purpose
Collect read-only evidence about the Wi-Fi driver and exposed radio capabilities before designing the Android AWDL adapter.

## Run on the tablet
1. Download `scripts/collect_wifi_audit.sh` from this branch, or copy it into Termux.
2. In Termux run:
   ```sh
   sh collect_wifi_audit.sh
   ```
3. The report is written to:
   `/sdcard/Download/y700-awdl-wifi-audit.txt`
4. Share that report for analysis. Review it first and redact SSIDs, MAC addresses, IP addresses, or other local-network details if present.

Root is not required for the first pass. If some paths are permission-denied, that is useful evidence; do not change permissions or SELinux policy to make the script pass.

## Safety
- The script only reads system properties, sysfs/procfs, interface metadata, and service status.
- It does not bring interfaces down/up, change channels, enable monitor mode, inject frames, load modules, alter firmware, or write to system/vendor partitions.
- Missing `iw`, unavailable sysfs paths, or permission-denied output are recorded as missing evidence rather than treated as a failure.

## What the report answers
- Which WLAN interfaces and PHY devices Android exposes.
- Whether `iw` reports monitor mode and supported interface combinations.
- Which driver is bound to the WLAN device, where exposed.
- Whether Qualcomm/ath-related modules and WLAN configuration/firmware paths are visible.
- What Android's Wi-Fi service reports.

## Important interpretation
A reported monitor interface capability does not prove frame injection. Successful frame injection also depends on driver and firmware behavior. We will not enable monitor mode or transmit test frames in this first audit.


## Next step — narrow read-only ZUXOS identity probe

The first unprivileged report was insufficient because Termux could not read `/proc/modules` or WLAN sysfs. Do not rerun that broad collector.

A separate, root-read-only probe is now available:
- Script: `scripts/collect_zuxos_wlan_identity.sh`
- Copy it to `/sdcard/Download/collect_zuxos_wlan_identity.sh`.
- Run exactly once in Termux:
  ```sh
  su -c 'sh /sdcard/Download/collect_zuxos_wlan_identity.sh'
  ```
- Report: `/sdcard/Download/y700-zuxos-wlan-identity.txt`

It records only the build/kernel identity, WLAN module names and metadata, driver binding, Qualcomm PCI ID/modalias, candidate WLAN module hashes/version strings, and the relevant `peach` firmware asset paths/hashes. It deliberately does not collect MAC addresses, SSIDs, IP addresses, or full dmesg/logcat.

### Safety boundary
The probe writes only its report under shared Download storage. It does not stop/start Wi-Fi, change channels, enable monitor mode, transmit frames, load/unload modules, modify firmware paths, change SELinux, or write to boot/vendor partitions. Review the report before sharing.
