# TB322FC ZUXOS Wi-Fi audit — 2026-12-25

## Collection metadata
- Device: Lenovo TB322FC
- Android release: 17
- Kernel: `6.6.139-android15-8-g5d4cdf2ffe45-ab16023396-4k`
- Collection time reported by device: 2026-12-25 13:47:12 +07
- Method: existing read-only Termux collector, `scripts/collect_wifi_audit.sh`
- Result: collector completed and wrote `/sdcard/Download/y700-awdl-wifi-audit.txt`.

## Direct observations
- Android property `init.svc.wificond` is `running`.
- `ro.boot.vendor.qspa.wlan` is `enabled`.
- `sys.qca1530` is `detect`.
- Vendor Wi-Fi configuration candidates visible to the collector:
  - `/vendor/etc/wifi/wcn7750/WCNSS_qcom_cfg.ini`
  - `/vendor/etc/wifi/qca6750/WCNSS_qcom_cfg.ini`
  - `/vendor/etc/wifi/kiwi_v2/WCNSS_qcom_cfg.ini`
  - `/vendor/etc/wifi/peach/WCNSS_qcom_cfg.ini`
  - `/vendor/etc/wifi/peach_v2/WCNSS_qcom_cfg.ini`
- Android reports firmware mount properties mapping `vendor.firmware_mnt` to block device `sde6`; the collector's assumed `/vendor/firmware` directory is absent.
- The collection process could not bind a Netlink socket (`Permission denied`).
- `iw` is not installed in the Termux environment.
- Termux was denied access to `dumpsys wifi` and `/proc/modules`.
- `cmd wifi status` returned exit code 255 without useful output.
- The collector did not expose WLAN sysfs driver links or module details under its current unprivileged access.

## What this proves
- The Android Wi-Fi framework's `wificond` service is running.
- The build exposes Qualcomm-related WLAN properties and multiple vendor configuration candidates.
- The firmware is mounted separately from the assumed `/vendor/firmware` path, with the mount property identifying `sde6`.

## What this does NOT prove
- The active chipset cannot be identified from the candidate configuration directory names alone.
- No active WLAN kernel driver, firmware image name/version, or netlink/vendor command capability was identified.
- Monitor mode, arbitrary management/action-frame TX/RX, injection, AWDL channel scheduling, and concurrent AP+AWDL operation remain untested and unknown.
- No AWDL or AirDrop operation was attempted.

## Next investigation
1. Add a read-only privileged collection pass using KernelSU `su` for narrowly scoped inspection of interface/sysfs/module/mount metadata. Do not change radio state, load modules, or write system files.
2. Install/use `iw` only as a diagnostic utility if available for this Android environment; its absence in the initial run is an environment limitation, not a driver capability result.
3. Inspect the actual mounted firmware location and vendor module directories by listing metadata only; do not dump secrets or Wi-Fi credentials.
4. Build a capability matrix only after active driver and interface evidence is available.

## Safety and privacy
- The shared report's device-specific Wi-Fi MAC property is intentionally not copied into this repository.
- The collector was read-only. No radio settings, kernel, firmware, or partitions were modified.
- This is a physical-device inventory result, not a monitor-mode, AWDL, build, or iPhone interoperability test.
