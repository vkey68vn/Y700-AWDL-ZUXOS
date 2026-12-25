# Port progress journal

## 2026-12-25 — Repository bootstrap and working rules

### Objective
Create the initial project foundation for investigating native AWDL/AirDrop on Lenovo Y700 Gen 4 TB322FC running ZUXOS.

### Work completed
- Created the initial project README on `main`.
- Created isolated development branch `port/awdl-android`.
- Added architecture, porting plan, known upstream evidence, and changelog documentation.
- Added mandatory Markdown-first working rules in `AGENTS.md`.

### Files added
- `AGENTS.md`
- `docs/ARCHITECTURE.md`
- `docs/PORTING_PLAN.md`
- `research/KNOWN_EVIDENCE.md`
- `CHANGELOG.md`

### Git record
- Repository: `vkey68vn/Y700-AWDL-ZUXOS`
- Working branch: `port/awdl-android`
- Bootstrap commit before source audit: `fff29ccc5d0dfe748f27d6791db06886f9f2197c`

### Validation
- Confirmed initial branch and handoff files exist.
- No Android build, AWDL runtime test, or iPhone interoperability test was performed.

## 2026-12-25 — Initial OWL and upstream source audit

### Objective
Determine whether OWL can be used as the direct Android port base and identify the first technical gate.

### Work performed
- Reviewed OWL repository metadata, README, CMake setup, source layout, and daemon layout.
- Reviewed the upstream macOS roadmap, experiment notes, and relevant Wi-Fi/Bluetooth patch.
- Updated the porting plan to make radio-driver feasibility the first engineering milestone.

### Findings
- OWL is archived and marked no longer maintained by its own README.
- OWL is GPL-3.0 licensed; reuse/derivative distribution must comply with that license.
- OWL requires active monitor mode and frame injection, plus libpcap/libev/libnl and Linux Netlink integration.
- OWL documents no concurrent AP connection: it takes exclusive use of the Wi-Fi interface for AWDL.
- OWL separates platform-independent AWDL logic in `src/` from platform-specific I/O and network integration in `daemon/`.
- Upstream macOS WCN7851/WCN7861 work is hardware reference, not an Android driver interface.

## 2026-12-25 — Read-only ZUXOS Wi-Fi audit tooling

### Objective
Prepare a safe way to collect runtime WLAN metadata without changing the tablet's radio state or boot/vendor partitions.

### Work performed
- Added a Termux-compatible read-only inventory script and guide.
- Reviewed Qualcomm vendor monitor API documentation and recorded its limits.
- No monitor mode was enabled and no frames were transmitted.

## 2026-12-25 — First physical TB322FC Wi-Fi audit received

### Objective
Interpret the unprivileged Termux report without treating permission failures as hardware limitations.

### Work performed
- Recorded Android 17 and kernel `6.6.139-android15-8-g5d4cdf2ffe45-ab16023396-4k`.
- Recorded `wificond` running, Qualcomm-related properties/configuration candidates, and firmware mount property pointing to `sde6`.
- Recorded missing `iw` and Termux denials for Netlink, WifiService, and `/proc/modules`.
- Omitted the Wi-Fi MAC from project notes.

### Findings
- The Termux report is a limited runtime snapshot. It did not identify the active driver or prove AWDL radio capability either way.

## 2026-12-25 — Upstream TB322FC Wi-Fi/AWDL source-tree audit

### Objective
Use the already shared board-specific source tree to establish hardware identity and extract existing Wi-Fi/AWDL implementation evidence before requesting further device-side work.

### Work performed
- Re-read `AGENTS.md`, progress journal, porting plan, and known evidence before edits.
- Inspected the upstream repository at commit/tree `4cd76d7f7f50146ddaf317ee4fb829fd38d91809`.
- Reviewed `boards/elden/board.toml`, `boards/elden/elden.dts`, `config/elden_config.toml`, Wi-Fi patch sections in `06-wifi-bt-usb-dp-gpu.patch`, README, performance notes, and AWDL-related experiment records.
- Established WCN7851 as the board-source Wi-Fi chipset baseline and WCN7861 as the Bluetooth companion.
- Identified firmware asset names/hashes and the board-specific UniXNU Wi-Fi implementation architecture.
- Reviewed upstream experiment #29/#49/#58/#62: AWDL interface and Mac-host AirDrop evidence; experiment #58 explicitly reports bidirectional native AirDrop with a host Mac.
- Recorded that macOS driver internals cannot be transplanted directly into Android and that iPhone-to-Android remains unproven.

### Files added/changed
- Added `research/UPSTREAM_TB322FC_WIFI_AWDL_SOURCE_AUDIT.md`.
- Updated `docs/PORTING_PLAN.md`.
- Updated `research/KNOWN_EVIDENCE.md`.
- Updated this journal.

### Git record
- Branch: `port/awdl-android`
- Source audit report commit: `9fe8586fb2d3502ee0c7ea88116691f66b925efc`
- Plan, evidence, and journal updates follow in this work unit.

### Checks actually performed
- Read upstream GitHub tree and board/source/config/patch/experiment content.
- Inspected Wi-Fi patch hunks for WMI/HTT setup, datapath, AWDL-aware polling, and station power-save handling.
- No device commands, Android build, monitor-mode test, frame transmission, or iPhone test were run.

### Findings / blockers / unknowns
- Board-source baseline is Qualcomm WCN7851 Wi-Fi 6; WCN7861 is Bluetooth.
- Upstream macOS source has a mature board-specific Wi-Fi driver and reports AWDL plus bidirectional AirDrop with a Mac host.
- The upstream driver is UniXNU/macOS-specific and cannot be dropped into an Android APK.
- Exact active ZUXOS Android WLAN driver binding, firmware image/version, and vendor API capabilities remain unknown.
- Native iPhone-to-Android AirDrop remains unverified.

### Next action
Inspect the Android ZUXOS vendor source/configuration and firmware package for WCN7851 driver binding, firmware naming, and exposed control paths. Only if source/package evidence cannot establish runtime binding should we ask for a narrow read-only KernelSU probe. No more broad unprivileged Termux collection is needed. No radio mutation, module loading, flashing, or partition changes.
