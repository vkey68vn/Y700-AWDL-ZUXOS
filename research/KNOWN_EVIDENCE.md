# Known evidence and limitations

## Android Qualcomm AWDL reference audit — 2026-12-25

Detailed report: `research/ANDROID_QUALCOMM_AWDL_REFERENCE_AUDIT.md`.

Primary reference: https://github.com/Th0rgal/qualcomm-airdrop
- Its project documentation reports native bidirectional AirDrop with iPhone Air, iPhone 13 mini, and an Apple-silicon MacBook on a Motorola Razr 60 Ultra / SM8750 / Android 15 / kernel 6.6.46 using Qualcomm `qca_cld3_peach_v2.ko`.
- Its handoff records concurrent normal `wlan0` STA plus AWDL vdevs, AWDL peer synchronization, IPv6/TCP/TLS/mDNS, and a bidirectional file transfer with matching SHA-256.
- The kernel approach patches `qcacld-3.0` and `qca-wifi-host-cmn`: concurrent NDI + radiotap monitor vdevs, WMI RX MAC filtering, raw AWDL Action/QoS Data TX bridge, and monitor/STA datapath coexistence. The userspace engine handles AWDL/TAP and AirDrop services.
- This is a same-SoC and `peach_v2` family implementation reference, not a drop-in module or verified Y700 port. The reference kernel 6.6.46 differs from the user's recorded ZUXOS 6.6.139 kernel; ABI/KMI/source/firmware must be matched.
- Independent SM8750 `peach_v2` monitor tooling reports monitor capture working but monitor-vdev TX not radiating on its tested firmware and warns that `rmmod` may hang. Exact driver/firmware revision and TX implementation therefore matter.

Secondary reference: https://github.com/cyan-lamp/OPAirDrop
- Useful for Android app/Rust protocol architecture and kernel integration patterns.
- Its device documentation targets specific OnePlus/ColorOS builds and has inconsistent chipset labels across documents/revisions. Do not reuse its prebuilt kernel payloads on Lenovo ZUXOS.

## User-owned Android package/runtime artifacts

Library file `01_properties.txt` (saved 2026-12-22) reports:
- `ro.product.device=OP6190L1`, OnePlus manufacturer/model OPD2415.
- `ro.product.device_for_attestation=TB322FC`.
- `ro.product.oplus.wlan.ko=/vendor/lib/modules/qca_cld3_wlan.ko`.
- `ro.boot.vendor.qspa.wlan=enabled`.

This is an OPlus/OnePlus software-environment snapshot identifying the underlying device as TB322FC. It is not the current ZUXOS runtime report and must not be treated as proof of the active ZUXOS WLAN module.

Library file `contents.xml` includes a `wlan_gng` build entry and a `peach` firmware file set (`amss20.bin`, `phy_ucode20.elf`, `aux_ucode20.elf`, `bdwlan.e*`, `regdb.bin`). This is package-manifest evidence only; it does not identify the firmware loaded by the current ZUXOS build.

## Hardware naming caveat

The previously inspected TB322FC board source identifies SM8750 / elden and labels the Wi-Fi component WCN7851. Android projects and package references variously label related `peach_v2` platforms WCN7851 or WCN7861. This discrepancy is unresolved. Prefer live PCI ID/modalias, driver name/version, source tag and firmware identity over a marketing chipset label. Until verified, refer to the target as SM8750 / `peach_v2`-candidate WLAN.

## Upstream TB322FC source audit

Reference project: https://github.com/chenyuhao0628/legion-y700-gen4-macos
Inspected source tree: `main` at `4cd76d7f7f50146ddaf317ee4fb829fd38d91809`.
Detailed analysis: `research/UPSTREAM_TB322FC_WIFI_AWDL_SOURCE_AUDIT.md`.

The board-specific source explicitly identifies TB322FC / elden / SM8750P and associates the WLAN implementation with WCN7851 and Bluetooth with WCN7861. The exact marketing part-number label should be cross-checked against the active Android PCI ID because separate Android `peach_v2` references disagree.

The upstream project pins the firmware asset family `amss20.bin`, `phy_ucode20.elf`, `aux_ucode20.elf`, board data, regulatory data, and QDSS by hashes/sizes, but does not ship proprietary firmware payloads. It has a board-specific UniXNU/macOS Wi-Fi driver with WMI/HTT, PCIe/DMA/SMMU datapath, ring handling, and AWDL-aware power/poll behavior. These are platform-specific driver mechanisms and are not directly reusable in Android.

The upstream experiment ledger records `awdl0` active, a WCN7851 5 GHz association, and bidirectional native AirDrop with a **host Mac** (experiment #58). This is strong evidence that the target hardware can support AWDL in that macOS driver environment. It does not prove Android support or native iPhone-to-Android AirDrop compatibility.

## OWL candidate audit

Repository: https://github.com/seemoo-lab/owl
- Language: C; upstream describes it as a userspace AWDL implementation for Linux and macOS.
- Repository status: archived / no longer maintained.
- License: GNU GPL-3.0.
- Radio requirements: active monitor mode and frame injection; Linux integration uses Netlink, with libpcap, libev, and libnl dependencies.
- Major limitation: OWL's README says it does not support concurrent connection to an access point; the Wi-Fi interface is exclusively used for AWDL.
- Architecture: protocol core is under `src/`; platform-dependent radio I/O and network integration are in `daemon/io.c` and `daemon/netutils.c`.
- Implication: do not copy/build the complete Linux daemon unchanged on Android. Treat the protocol core as a candidate for a controlled port, and design a new Android radio/network adapter only after proving the ZUXOS driver can provide the required frame and channel operations.
- Licensing gate: any code copied or derived from OWL must comply with GPL-3.0.

## Qualcomm Android WLAN API evidence

Android's upstream Qualcomm vendor header documents `QCA_NL80211_VENDOR_SUBCMD_SET_MONITOR_MODE`. Its described purpose is to forward configured TX/RX frame categories from the client interface to an active monitor interface for packet capture. The same documentation explicitly leaves actual frame forwarding dependent on the WLAN driver/firmware/hardware design. This is not proof of raw frame injection, arbitrary AWDL action-frame transmission, or AWDL channel scheduling.
- Reference: https://android.googlesource.com/platform/external/wpa_supplicant_8/+/master/src/common/qca-vendor.h (monitor command documentation around lines 917–938).
- The existence of a generic Qualcomm vendor API does not prove the specific TB322FC ZUXOS build implements or exposes it.

Linux ath12k discussion for WCN7851/QCN9274 reported monitor-mode operation as unsupported at that time; later WCN7850 patch discussion is separate evidence and must not be assumed to apply to the Android vendor WLAN stack. Linux ath12k and Qualcomm's Android vendor driver are distinct software stacks.
- Reference: https://lists.infradead.org/pipermail/ath12k/2024-August/003581.html
- Reference: https://lists.infradead.org/pipermail/ath12k/2025-April/006768.html

## TB322FC physical-device audit — 2026-12-25

An unprivileged Termux collection on Android 17 / kernel `6.6.139-android15-8-g5d4cdf2ffe45-ab16023396-4k` completed and saved its report.
- `wificond` is running.
- Qualcomm-related boot/property signals exist (`ro.boot.vendor.qspa.wlan=enabled`, `sys.qca1530=detect`), and several vendor Wi-Fi configuration directories are present. These do not identify the active chipset or module by themselves.
- Firmware mount properties identify `vendor.firmware_mnt` as block device `sde6`; the collector's assumed `/vendor/firmware` path is absent.
- Termux could not bind Netlink, inspect `/proc/modules`, or dump WifiService; `iw` is not installed. WLAN sysfs details were not exposed in this pass.
- This initial audit does not prove monitor mode, injection, action-frame TX/RX, channel scheduling, or concurrency either way.
- A device Wi-Fi MAC observed in the raw report is intentionally omitted from repository documentation.

## Device target and current unknowns

- Lenovo Legion Y700 Gen 4, model TB322FC / elden, SM8750.
- OS target: ZUXOS / Android 17; reported kernel `6.6.139-android15-8-g5d4cdf2ffe45-ab16023396-4k`.
- A previously supplied firmware identifier: `TB322_ZUXOS_1.5.10.259`.
- Board-source WLAN label: WCN7851; Android `peach_v2` naming conflict remains unresolved until live PCI ID is known.
- Still unknown on the current ZUXOS build: exact active Android WLAN module, driver version/source tag, loaded firmware image/version, Android HAL/vendor API exposure, arbitrary management/action-frame TX/RX, NDI/monitor concurrency, channel scheduling, and AP+AWDL coexistence.

No claim of working Android AWDL or iPhone AirDrop interoperability on the Y700 is made at this stage.


## Live ZUXOS WLAN identity — 2026-12-25

Detailed report: `research/ZUXOS_LIVE_WLAN_IDENTITY.md`.

The user's read-only KernelSU report from the installed ZUXOS 2.5.10.031 build (Android 17, kernel 6.6.139) establishes:
- `wlan0` is PCI `17cb:110e`, modalias `pci:v000017CBd0000110E...`, bound to `cnss_pci`.
- Active loaded module is `qca_cld3_peach_v2`; module file `/vendor_dlkm/lib/modules/qca_cld3_peach_v2.ko`, SHA-256 `0e41574c4135da55b65fe780f7303392575373f99a23f5ce918cef3e6f39fc9f`.
- Firmware family is `/vendor/firmware_mnt/image/peach/`; `amss20.bin` SHA-256 `848a2f049ccfcdf4831a3983b19e2956830d094cf62c0e257f5ded4ed31120c1`; `phy_ucode20.elf`, `aux_ucode20.elf`, `bdwlan.elf`, and `regdb.bin` hashes are recorded in the detailed report.
- This is a direct active driver-family/firmware-family match to the primary SM8750 Android AWDL reference, not merely a board-tree inference.

Still unknown: module `vermagic`/source version, embedded `QWLAN_VERSIONSTR`, exact qcacld/qca-wifi-host-cmn source base and KMI, runtime monitor RX/TX, raw AWDL frame path, NDI concurrency, channel scheduling, and native iPhone compatibility. Do not treat the reference module or patch as drop-in for kernel 6.6.139.


## Reference patch compatibility review — 2026-12-25

The primary Android AWDL reference handoff reports a hardware-verified Razr 60 Ultra configuration using SM8750, PCI/module family 17cb:110e / qca_cld3_peach_v2, stock driver version 5.2.1.114E, and kernel 6.6.46. It reports concurrent 5 GHz STA + AWDL and native iPhone AirDrop with bidirectional SHA-256-verified transfer. Its patch set changes HDD, WMA, P2P, DP monitor filters/rings, netdevice lifecycle, and userspace owly standalone; the handoff enforces exact structure-size and module-version CRC parity. Current Y700 has the same PCI ID and module family but kernel 6.6.139 and unknown driver version/config CRC. This is a strong source-port match, not a binary ABI match. See research/ANDROID_QUALCOMM_AWDL_REFERENCE_AUDIT.md and research/ZUXOS_LIVE_WLAN_IDENTITY.md.


## Android source availability check — 2026-12-25

Inspected the public TB322FC kernel repository h0cheung/tb322fc-linux-kernel (default branch v7.2.8-elden; branches include v7.2-elden and v7.2.8-elden) and the ArmadaOS-Freedom TB322FC kernel integration. These are Linux 7.2.x mainline-derived kernel/board-source projects. The ArmadaOS published out-of-tree kernel directories inspected contain ALS bridge and AW882xx sources, not qcacld-3.0 or qca-wifi-host-cmn. They are useful for board DTS and Linux bring-up, but are not the Android vendor WLAN source base needed to rebuild ZUXOS qca_cld3_peach_v2. A public LKML discussion by a TB322FC bring-up researcher states no public downstream tree covering the board was known at that time. Do not treat this as proof that no private or later source release exists. Current Android WLAN source revision remains a blocker.


## Deeper stock-module capability baseline — 2026-12-25

The uploaded active `qca_cld3_peach_v2.ko` ELF symbol table contains stock Qualcomm monitor-mode control/lifecycle, monitor RX/TX ring configuration, management TX/RX, vendor Action-frame/OUI, NAN, and NDI datapath/concurrency code. Representative names include `dp_vdev_set_monitor_mode_buf_rings_tx_2_0`, `dp_vdev_set_monitor_mode_rings`, `wma_mgmt_unified_cmd_send`, `send_mgmt_cmd_tlv`, `hdd_sendactionframe`, `action_oui_send`, `os_if_nan_process_ndi_create`, and `wma_add_sta_ndi_mode`. This suggests the AWDL port can investigate extending existing Qualcomm paths rather than implementing every radio primitive from zero.

Important limits: NAN/NDI is not AWDL; symbol presence does not prove monitor-vdev TX radiates, arbitrary AWDL Vendor Action/QoS Data TX/RX, required concurrent vdev combinations, off-channel scheduling, or STA coexistence. The symbols are largely internal/local implementation details, not a userspace API. No AWDL-specific symbol namespace was identified in the filtered names, but source comparison is needed before concluding any patch is absent.

The module's vermagic is `6.6.139-android15-8-maybe-dirty-4k`; the reported running kernel string is `6.6.139-android15-8-g5d4cdf2ffe45-ab16023396-4k`. These share the base kernel/Android/4k tuple but have different local-version suffixes; do not call them exact string matches. The uploaded binary SHA-256 does match the live module hash recorded in the device report. Detailed analysis: `research/ZUXOS_LIVE_WLAN_IDENTITY.md`.


## Y700 stock-module to AWDL patch mapping — 2026-12-25

The exact user-uploaded `qca_cld3_peach_v2.ko` is byte-identical to the active module hash in the live ZUXOS report. Static ELF inspection confirms generic monitor lifecycle/RX-TX rings, management TX/RX, Action/OUI, NAN/NDI and STA/NDI policy symbol families. The primary Android AWDL patch series adds cross-layer integration around these primitives: concurrent NDI + monitor lifecycle, WMA raw AWDL TX, WMI hardware RX MAC filtering and P2P event handling, plus DP monitor RX descriptor/filter/ring coexistence.

Detailed mapping: `research/Y700_REFERENCE_PATCH_MAPPING.md`.

Evidence limits:
- Existing symbols are not proof of raw AWDL Action/QoS Data TX/RX, ACK filtering, off-channel scheduling, or concurrent STA/AWDL.
- The 584 Y700 module-version CRC entries cannot be compared to the reference's 1,209-entry ABI gate without exact matching target `Module.symvers`, source revision and generated configuration.
- Module vermagic local suffix `-maybe-dirty` differs from the running kernel's git suffix; the SHA-256 equality proves binary identity, not compatibility of a rebuilt module.
- Exact ZUXOS qcacld-3.0 / qca-wifi-host-cmn / fw-api source and build outputs remain the principal blocker.

No Y700 radio mutation, module load/unload, Android build, or native iPhone test was performed.
