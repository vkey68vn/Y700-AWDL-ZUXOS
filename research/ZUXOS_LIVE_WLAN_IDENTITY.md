# Live ZUXOS WLAN identity — 2026-12-25

## Collection provenance
User supplied the output of `scripts/collect_zuxos_wlan_identity.sh` from the currently installed Lenovo TB322FC. The collection completed read-only at 2026-12-25 13:55:57 +07. No device state was changed.

## Exact build and kernel
- Model/device: `TB322FC`
- Product: `TB322FC_PRC`
- Fingerprint: `Lenovo/TB322FC_PRC/TB322FC:17/CQ2A.260712.001/ZUXOS_2.5.10.031_261126_PRC:user/release-keys`
- Incremental: `TB322FC_CN_OPEN_USER_Q00041.1_A17_ZUXOS_2.5.10.031_ST_261126`
- Android: 17
- Kernel: `6.6.139-android15-8-g5d4cdf2ffe45-ab16023396-4k`
- Architecture: aarch64

This is the ZUXOS 2.5.10.031 build, not the older 1.5.10.259 build mentioned in earlier project notes.

## Active WLAN driver and PCI identity
- Interface: `wlan0`
- PCI BDF: `0000:01:00.0`
- PCI vendor/device: `17cb:110e`
- PCI class: `0x028000`
- Modalias: `pci:v000017CBd0000110Esv000017CBsd0000110Ebc02sc80i00`
- Bound PCI driver: `cnss_pci`
- Loaded WLAN module: `qca_cld3_peach_v2`
- Loaded module size: 12,939,264 bytes
- Module is marked proprietary/out-of-tree by kernel taint `O`.

This conclusively resolves the active driver-family question: the current ZUXOS build is running the Qualcomm `peach_v2` WLAN module on PCI ID `17cb:110e`. This is a much stronger match to the same-SoC Android AWDL reference than the earlier board-tree-only inference. Do not infer a marketing chipset name solely from this PCI ID; use the tuple above.

## Module inventory and digest
Active module file:
- `/vendor_dlkm/lib/modules/qca_cld3_peach_v2.ko`
- SHA-256: `0e41574c4135da55b65fe780f7303392575373f99a23f5ce918cef3e6f39fc9f`

Other installed alternatives (not loaded in this report):
- `qca_cld3_kiwi_v2.ko` — `8d8fb509e4fb7c2de8b3c9fbecd3cfe94ed08cdba655002471fafc2fe59258a5`
- `qca_cld3_peach.ko` — `8675d3c5e82bb684ad4750a7cb3b88684cb0e52f694469e5f3b81c3e05202753`
- `qca_cld3_qca6750.ko` — `95362ffcb16166bee23c97de245544174b4dd725c7b60adfab83daa60f640a99`
- `qca_cld3_wcn7750.ko` — `a64f33462cb3c96cd2c19f49fa83045f90bd6cdb51a4a9cd024c4b0c263417c6`

The other WLAN-related loaded modules include `cnss2`, `cnss_nl`, `cnss_utils`, `cnss_prealloc`, `cnss_plat_ipc_qmi_svc`, and `wlan_firmware_service`.

## Firmware identity
Active firmware directory reported:
`/vendor/firmware_mnt/image/peach/`

Important payload digests:
- `amss20.bin`: `848a2f049ccfcdf4831a3983b19e2956830d094cf62c0e257f5ded4ed31120c1`
- `phy_ucode20.elf`: `092f97c96cec23892f32d5f0db0858ba49312c0592f35bb2e60299e30055d452`
- `aux_ucode20.elf`: `7b9bbb9bb6d1df0fb39d8067d9829f5ec096f06c9af9d7d6e2e6d28b194f1206`
- `bdwlan.elf`: `c6f861550a711335e682df1c8be4a0384ba361d560225c06da23e32de014a19e`
- `regdb.bin`: `84b55a5691d02b78b96face90b2ba69718a2e617434ffb888a4943b9d2ada5a5`

The device also exposes many `bdwlan.e*` board-data fragments. Their full digest list is retained in the user's original report; the core identities above are sufficient for the initial comparison. The presence of firmware files and hashes does not alone prove which exact board-data fragment the firmware selected at runtime.

## Comparison with Android AWDL reference
The active tuple `SM8750 + PCI 17cb:110e + qca_cld3_peach_v2 + peach/amss20.bin` directly matches the driver-family and firmware-family labels used by the Android Qualcomm AirDrop reference, `Th0rgal/qualcomm-airdrop`. This upgrades the prior assessment from “same SoC / likely related driver family” to “same active Qualcomm driver family and firmware family”.

It still does **not** mean the reference patch is binary-compatible or directly applicable:
- Reference test kernel: 6.6.46; current ZUXOS kernel: 6.6.139 Android 15.
- Current module `vermagic`, `srcversion`, embedded `QWLAN_VERSIONSTR`, exact qcacld/qca-wifi-host-cmn source tag, build config, and KMI are not yet known.
- The exact reference patch base commit must be compared with the ZUXOS source base before adapting any hunk.
- The report does not test monitor RX/TX, arbitrary AWDL action/QoS frame injection, NDI concurrency, channel scheduling, or iPhone interoperability.

## Engineering decision and next steps
1. Use `qca_cld3_peach_v2` and PCI ID `17cb:110e` as the definitive live ZUXOS WLAN target tuple.
2. Stop asking for generic chipset or WLAN identity collection; this gate is complete.
3. Next inspect the primary Android reference patch in detail and identify its exact upstream qcacld/qca-wifi-host-cmn base/revision.
4. Locate the matching Lenovo/ZUXOS Android kernel/vendor source or firmware package source manifests and compare driver source, module metadata, KMI, and firmware.
5. Build a source-level patch applicability matrix before implementation. Do not install the reference .ko, unload/reload stock modules, enable monitor mode, inject frames, replace firmware, flash, or alter partitions.
6. A userspace APK alone cannot implement the missing kernel/firmware radio path. Keep the deliverable architecture split between a removable KernelSU/vendor driver integration (only if required and after compatibility proof) and an Android userspace AWDL/AirDrop service/app.

## Validation status
- Read-only live identity report received and interpreted.
- Driver/PCI/firmware identity recorded from user-supplied report.
- No module binary was loaded by this project, no build was performed, and no AWDL or iPhone test was run.
