# Known evidence and limitations

## Upstream macOS project
Reference project: https://github.com/chenyuhao0628/legion-y700-gen4-macos

Relevant upstream material reviewed:
- `patches/v0.15.0-elden/06-wifi-bt-usb-dp-gpu.patch`
- `config/roadmap.toml`
- `config/experiments.jsonl`

The upstream project documents WCN7851 Wi-Fi 6 / WCN7861 Bluetooth 6 bring-up for the TB322FC hardware family. Its macOS driver and firmware work is not an Android driver interface and cannot be transplanted directly into ZUXOS. The patch includes platform-specific Bluetooth, firmware, and Wi-Fi implementation changes; it is reference evidence, not an Android-ready patch.

Previously reported upstream experiment evidence indicates bidirectional AWDL with a Mac host. This is not evidence of iPhone-to-Android AirDrop compatibility. The upstream AirDrop roadmap item was still in progress, with byte-for-byte transfer verification remaining an acceptance requirement.

## OWL candidate audit
Repository: https://github.com/seemoo-lab/owl
- Language: C; upstream describes it as a userspace AWDL implementation for Linux and macOS.
- Repository status: archived / no longer maintained.
- License: GNU GPL-3.0.
- Radio requirements: active monitor mode and frame injection; Linux integration uses Netlink, with libpcap, libev, and libnl dependencies.
- Major limitation: OWL's README says it does not support concurrent connection to an access point; the Wi-Fi interface is exclusively used for AWDL.
- Architecture: AWDL protocol core is under `src/`; platform-dependent radio I/O and networking are in `daemon/io.c` and `daemon/netutils.c`.
- Implication: do not copy/build the complete Linux daemon unchanged on Android. Treat the protocol core as a candidate for a controlled port, and design a new Android radio/network adapter only after proving the ZUXOS driver can provide the required frame and channel operations.
- Licensing gate: any code copied or derived from OWL must comply with GPL-3.0. Keep it isolated and do not assume it can be combined into a differently licensed closed component.

## Qualcomm Android WLAN API evidence
Android's upstream Qualcomm vendor header documents `QCA_NL80211_VENDOR_SUBCMD_SET_MONITOR_MODE`. Its described purpose is to forward configured TX/RX frame categories from the client interface to an active monitor interface for packet capture. The same documentation explicitly leaves actual frame forwarding dependent on the WLAN driver/firmware/hardware design. This is not proof of raw frame injection, arbitrary AWDL action-frame transmission, or AWDL channel scheduling.
- Reference: https://android.googlesource.com/platform/external/wpa_supplicant_8/+/master/src/common/qca-vendor.h (monitor command documentation around lines 917–938).
- The existence of a generic Qualcomm vendor API does not prove the specific TB322FC ZUXOS build implements or exposes it.

Linux ath12k discussion for WCN7851/QCN9274 reported monitor-mode operation as unsupported at that time; later WCN7850 patch discussion is separate evidence and must not be assumed to apply to the Android vendor WLAN stack. Linux ath12k and Qualcomm's Android vendor driver are distinct software stacks.
- Reference: https://lists.infradead.org/pipermail/ath12k/2024-August/003581.html
- Reference: https://lists.infradead.org/pipermail/ath12k/2025-April/006768.html

## TB322FC physical-device audit — 2026-12-25
An unprivileged Termux collection on Android 17 / kernel `6.6.139-android15-8-g5d4cdf2ffe45-ab16023396-4k` completed and saved its report. The observations and limitations are recorded in `research/DEVICE_WIFI_AUDIT_2026-12-25.md`.
- `wificond` is running.
- Qualcomm-related boot/property signals exist (`ro.boot.vendor.qspa.wlan=enabled`, `sys.qca1530=detect`), and several vendor Wi-Fi configuration directories are present. These do not identify the active chipset by themselves.
- Firmware mount properties identify `vendor.firmware_mnt` as block device `sde6`; the collector's assumed `/vendor/firmware` path is absent.
- Termux could not bind Netlink, inspect `/proc/modules`, or dump WifiService; `iw` is not installed. WLAN sysfs details were not exposed in this pass.
- This initial audit does not prove monitor mode, injection, action-frame TX/RX, channel scheduling, or concurrency either way.
- A device Wi-Fi MAC observed in the raw report is intentionally omitted from repository documentation.

## Device target
- Lenovo Legion Y700 Gen 4
- Model: TB322FC
- OS target: ZUXOS / Android
- A previously supplied firmware identifier: TB322_ZUXOS_1.5.10.259

## Explicit unknowns
- Exact active Wi-Fi chipset, driver, firmware image/version, and Android HAL/vendor interface on the current ZUXOS build.
- Whether the driver permits the management/action-frame TX/RX and channel scheduling behavior AWDL requires.
- Whether BLE discovery and AirDrop session/authentication can be implemented compatibly on Android.
- Whether a kernel/vendor change is necessary.

No claim of working Android AWDL or iPhone AirDrop interoperability is made at this stage.
