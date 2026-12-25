# Android Qualcomm AWDL reference audit — 2026-12-25

## Objective

Identify an existing Android implementation that has demonstrated native Apple AirDrop on the same Qualcomm SM8750 / `peach_v2` driver family, and assess what can safely be reused for the Lenovo Y700 Gen 4 TB322FC running ZUXOS.

## Primary reference: Th0rgal/qualcomm-airdrop

Repository: https://github.com/Th0rgal/qualcomm-airdrop

Inspected references:
- `docs/AWDL-SPEC.md`
- `HANDOFF.md`
- `patches/0001-qcacld-3.0-sm8750-concurrent-awdl.patch`
- `patches/0002-qca-wifi-host-cmn-peach-awdl-mon-coexist.patch`

The project reports native bidirectional AirDrop tests against iPhone Air, iPhone 13 mini, and an Apple-silicon MacBook on a Motorola Razr 60 Ultra, SM8750, Android 15, kernel 6.6.46, with a Qualcomm `qca_cld3_peach_v2.ko` WLAN driver. Its handoff records successful AWDL peer synchronization, bidirectional IPv6/TCP/TLS/mDNS over `awdl0`, and a file transfer whose sender/receiver SHA-256 values match. These are upstream project claims and have not been independently reproduced on the Y700.

### Driver architecture extracted from the reference

- Patch the Android Qualcomm `qcacld-3.0` and `qca-wifi-host-cmn` source, not the Android application.
- Create a concurrent NDI firmware vdev plus a radiotap monitor netdev while preserving the normal `wlan0` STA connection.
- Use Qualcomm WMI RX MAC filtering for hardware ACK reception.
- Add a driver-side raw TX bridge for AWDL Vendor Action frames (Apple OUI `00:17:f2`) and unassociated QoS Data frames (`FC=0x0088`).
- Preserve STA RXDMA/monitor coexistence and channel/DBS policy.
- Run an AWDL userspace engine (`owly`/omdrop family) over a TAP interface; the app layer handles BLE wake/discovery and file-transfer UI/protocol.

This is a strong implementation reference for the same SoC generation and `peach_v2` driver family. It is not a drop-in binary or patch set for the Y700.

### Compatibility blockers before any patch can be reused

- The reference's tested kernel is Android 15 / Linux 6.6.46; the user's recorded ZUXOS kernel is `6.6.139-android15-8-g5d4cdf2ffe45-ab16023396-4k`. Kernel ABI, KMI CRCs, compiler configuration, struct layouts, vendor config fragments, and WLAN source revision must be matched.
- The exact Y700 active WLAN module, `QWLAN_VERSIONSTR`, source tag, firmware package, PCI ID, and module unload/reload lifecycle are not yet established for the current ZUXOS installation.
- A separate SM8750/peach_v2 tooling repository reports monitor capture working but monitor-vdev TX not radiating on its tested firmware, and warns that `rmmod` can hang in `cnss_driver_event_post`. This is a conflicting result, not something to ignore. It demonstrates that chipset/SoC similarity alone is insufficient; exact driver/firmware build and TX path matter.
- Therefore do not install the prebuilt `.ko`, unload the stock driver, alter firmware paths, or use the upstream runtime scripts on the Y700 at this stage.

## Secondary reference: cyan-lamp/OPAirDrop

Repository: https://github.com/cyan-lamp/OPAirDrop

This is a much larger Android/Rust implementation with native AirDrop protocol handling, Android app integration, and Qualcomm kernel modules. It is useful for protocol and app-layer reference. However, its documentation has inconsistent chipset labels across revisions and targets specific OnePlus/ColorOS SM8750/SM8850 builds. Do not assume its kernel payloads or device guards apply to Lenovo ZUXOS.

## Hardware naming caveat

The previously inspected TB322FC board source labels the WLAN component WCN7851. Other Android references identify the `peach_v2` family as WCN7851 or WCN7861 depending on source/revision, and some explicitly distinguish PCI IDs `17cb:1107` (kiwi family) and `17cb:110e` (peach family). The available sources do not conclusively reconcile the marketing part number for this exact Y700 unit.

For porting decisions, prefer verifiable identifiers in this order:
1. Active PCI device ID and driver modalias from the running target.
2. Loaded module name, `vermagic`, `srcversion`, `QWLAN_VERSIONSTR`, and build/source tag.
3. Firmware image/config paths and hashes.
4. Board-tree marketing chipset label.

Until those are collected for the current ZUXOS image, refer to the target as **SM8750 / Qualcomm `peach_v2`-candidate WLAN**, not as a conclusively identified WCN7851/WCN7861 part.

## Existing user-owned evidence reviewed

### Library snapshot: `01_properties.txt`

The saved snapshot dated 2026-12-22 reports:
- `ro.product.device=OP6190L1`, manufacturer OnePlus, model OPD2415.
- `ro.product.device_for_attestation=TB322FC`.
- `ro.product.oplus.wlan.ko=/vendor/lib/modules/qca_cld3_wlan.ko`.
- `ro.boot.vendor.qspa.wlan=enabled`.

This is evidence of an OPlus/OnePlus software environment identifying the underlying hardware as TB322FC, not proof of the active driver on the current ZUXOS installation. The snapshot must not be silently treated as a ZUXOS report.

### Library snapshot: `contents.xml`

The saved firmware/package manifest contains a `wlan_gng` build entry and a `peach` firmware asset set including `amss20.bin`, `phy_ucode20.elf`, `aux_ucode20.elf`, `bdwlan.e*`, and `regdb.bin`. It identifies a package's firmware layout; it does not establish which firmware image is loaded by the current ZUXOS build.

## Decision

Use `Th0rgal/qualcomm-airdrop` as the primary Android driver/AWDL reference because it reports real iPhone interoperability on SM8750 with the `peach_v2` Qualcomm WLAN family. Reuse its architecture and adapt source only after the exact Y700 ZUXOS WLAN source/ABI is identified. Do not reuse its prebuilt module.

## Next engineering gate

Perform a narrow, read-only inventory against the **currently installed ZUXOS** to resolve:
- current build fingerprint and kernel release;
- active WLAN module path/name and loaded state;
- module `vermagic`, `srcversion`, and embedded Qualcomm WLAN version string if exposed;
- WLAN PCI ID/modalias;
- actual firmware paths and `amss20.bin`/board-data identities;
- relevant source/build tag or vendor source package availability.

No module unload/load, monitor-mode switch, channel change, packet injection, firmware replacement, flashing, or partition write is part of this gate.


## Deeper primary-reference handoff and patch review — 2026-12-25

The primary reference's current handoff identifies its verified device as Motorola Razr 60 Ultra / SM8750 / WCN7851 peach_v2, Android 15 kernel 6.6.46-android15-8-gdc5d78f28e6b-ab12946690-4k. It records stock Qualcomm driver version 5.2.1.114E and a RAM-only patched module workflow. Its reported real-iPhone native AirDrop acceptance includes native discovery, bidirectional transfers, and matching SHA-256 while the normal 5 GHz STA connection remains active. These are upstream hardware-verification claims; not Y700 results.

### Important implementation details from the handoff and patches
- The driver implementation is not a small monitor-mode toggle. It adds an NDI firmware vdev, a radiotap monitor netdev, WMI TX bridging and RX MAC filtering, plus DP monitor ring/filter changes.
- The handoff records a strict ABI-parity gate: vendor config fragments had to be merged, and key structure sizes plus 1,209 module-version CRCs had to match before the module was accepted. This demonstrates why matching only kernel major/minor or SoC is unsafe.
- The source patch changes cross-layer HDD/DP/WMA/P2P behavior, monitor RX descriptor offsets, netdevice lifecycle, and cleanup. A partial cherry-pick can break normal STA RX or leave interfaces/resources behind.
- Userspace owly standalone is a separate deliverable; it uses the native monitor device plus TAP and avoids assuming the standard D-Bus/Polkit/Linux desktop integration.
- The latest upstream commit inspected is a2a898905e11b5d811f03465188704fbf7c881a6 (2026-12-18). Its message changes the reference's default AWDL channel to 6 / 2437 MHz to achieve cross-band DBS alongside 5/6 GHz STA and avoid EAPOL handshake disruption on the reference device. This is a reference-specific observation, not a channel recommendation to apply blindly to Y700.

### Direct comparison against live Y700 identity
| Dimension | Reference device | Current Y700 ZUXOS | Assessment |
|---|---|---|---|
| SoC family | SM8750 | SM8750 / TB322FC board source | Same family |
| WLAN PCI | 17cb:110e peach | 17cb:110e | Exact PCI ID match |
| WLAN module family | qca_cld3_peach_v2 | qca_cld3_peach_v2 | Exact module family match |
| Firmware family | peach, amss20.bin | peach, amss20.bin | Exact filename/family match; hashes need direct comparison with reference artifact |
| Kernel | 6.6.46 | 6.6.139-android15 | Different kernel build |
| Driver version | 5.2.1.114E | Not exposed in supplied report | Unknown |
| Module ABI/config CRC | Reference enforced exact parity | Y700 values not available | Blocking |
| Native iPhone AirDrop | Reported pass on Razr | Not tested | Unproven |

### Decision
The hardware/PCI/module-family match is now strong enough to use the upstream patch series as the primary source port base. It is not sufficient to transplant its prebuilt .ko or apply the patch without source-base and ABI reconciliation. Next work is to map the exact patch prerequisites and locate the Y700/ZUXOS qcacld and qca-wifi-host-cmn source revision/build config. Do not run the upstream load scripts or touch the radio.
