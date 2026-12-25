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

## Device target
- Lenovo Legion Y700 Gen 4
- Model: TB322FC
- OS target: ZUXOS / Android
- A previously supplied firmware identifier: TB322_ZUXOS_1.5.10.259

## Explicit unknowns
- Exact Wi-Fi driver/firmware interface exposed by the current ZUXOS build.
- Whether the driver permits the management/action-frame and channel scheduling behavior AWDL requires.
- Whether BLE discovery and AirDrop session/authentication can be implemented compatibly on Android.
- Whether a kernel/vendor change is necessary.

No claim of working Android AWDL or iPhone AirDrop interoperability is made at this stage.
