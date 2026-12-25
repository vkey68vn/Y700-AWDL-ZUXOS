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
- Confirmed `README.md` exists on `main`.
- Confirmed `AGENTS.md`, this journal, architecture, porting plan, and known-evidence files exist on `port/awdl-android`.
- No Android build, AWDL runtime test, or iPhone interoperability test has been performed.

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
- OWL separates platform-independent AWDL logic in `src/` from platform-specific I/O and network integration in `daemon/`. A wholesale Android build is not a viable assumption.
- The macOS project's WCN7851/WCN7861 work is valuable hardware reference, but its macOS drivers/firmware integration is not directly reusable as an Android driver.
- Upstream Mac-host AWDL evidence does not establish native iPhone AirDrop compatibility.

### Files changed
- `research/KNOWN_EVIDENCE.md`
- `docs/PORTING_PLAN.md`
- `logs/PORT_PROGRESS.md`

### Git record
- Branch: `port/awdl-android`
- Evidence update commit: `b5a47a42573e9b160f3e0bce540a682fa9425bf0`
- Port-plan update commit: `f08489c8ce1611cf98f1ca53b8f0c902255ed743`
- This journal update is committed immediately after the above research updates.

### Checks actually performed
- GitHub source/metadata review of OWL.
- Read OWL README, CMakeLists, source and daemon directory listings.
- Read the relevant upstream macOS patch and roadmap/experiment material.
- No source code has been copied.
- No Android NDK build, device command, radio injection, or iPhone test has been run.

### Blockers / unknowns
- Exact Android Wi-Fi driver/firmware interface on the current TB322FC ZUXOS build is not yet mapped.
- Active monitor/action-frame TX/RX and channel scheduling support are unknown.
- Concurrent normal Wi-Fi + AWDL behavior is unknown.
- OWL's GPL-3.0 obligations must be respected if code is reused.

### Next action
Map the current ZUXOS Wi-Fi stack (chip/driver/firmware, Android Wi-Fi HAL, exposed interfaces, monitor/injection and channel-control capabilities). Produce a capability matrix before deciding whether an Android userspace adapter is possible or a KernelSU/vendor-level change is required. Do not flash or modify partitions.

## 2026-12-25 — Read-only ZUXOS Wi-Fi audit tooling

### Objective
Prepare a safe way to identify the current Android Wi-Fi driver and exposed radio capabilities without changing the tablet's radio state or boot/vendor partitions.

### Work performed
- Re-read `AGENTS.md`, the progress journal, porting plan, and known-evidence notes before editing.
- Added a Termux-compatible read-only inventory script.
- Added a run guide and privacy warning.
- Reviewed Android's upstream Qualcomm vendor API documentation. The documented packet-monitor command forwards configured TX/RX frame classes to an active monitor interface; it does not establish arbitrary raw frame injection or AWDL support.
- Recorded the distinction between Linux ath12k evidence and the separate Android vendor WLAN stack.

### Files added/changed
- Added `scripts/collect_wifi_audit.sh`.
- Added `docs/WIFI_AUDIT_GUIDE.md`.
- Updated `research/KNOWN_EVIDENCE.md`.
- Updated `docs/PORTING_PLAN.md`.
- Updated `logs/PORT_PROGRESS.md`.

### Git record
- Branch: `port/awdl-android`
- Collector commit: `7ccb4158f462a38fa5b1e3b0d5b8888e83d251c4`
- Guide commit: `7c5be098bf5af2f923088ee62adc53f1faf00a9b`
- Qualcomm API evidence commit: `2c253ede7e718bd6f60811f8eca7a8296beaa9a8`
- Port-plan commit: `46b2939084bb2a171e3508ff4a60e9b99384a004`
- This journal update is committed after the above work.

### Checks actually performed
- Re-read the project working rules and current handoff documents.
- Reviewed Android upstream Qualcomm vendor API documentation and relevant ath12k discussion references.
- Confirmed GitHub accepted the new collector and guide commits.
- The script has not yet been run on the physical TB322FC. No monitor mode was enabled, no frames were transmitted, and no device settings were changed.

### Findings / limitations
- A Qualcomm packet-monitor API is not equivalent to arbitrary management/action-frame injection.
- A generic Android API declaration does not prove that the exact ZUXOS driver/firmware implements it.
- Linux ath12k monitor-mode status must not be conflated with Android's proprietary/vendor WLAN stack.
- Device-specific driver, firmware, channel scheduling, and concurrency capabilities remain unknown until the report is collected.

### Next action
Run `scripts/collect_wifi_audit.sh` in Termux on the TB322FC and share `/sdcard/Download/y700-awdl-wifi-audit.txt`. Review/redact local SSIDs, MAC addresses, and IP addresses before sharing. Then map actual driver capabilities and decide whether userspace-only integration is feasible.

## 2026-12-25 — First physical TB322FC Wi-Fi audit received

### Objective
Interpret the user's first on-device Termux report and update the radio-feasibility handoff without overstating what an unprivileged audit can prove.

### Work performed
- Reviewed the complete user-provided audit output.
- Recorded Android 17 and kernel `6.6.139-android15-8-g5d4cdf2ffe45-ab16023396-4k`.
- Recorded that `wificond` is running and Qualcomm-related WLAN properties/configuration candidates are present.
- Recorded that firmware mount properties point to block device `sde6`, while the collector's assumed `/vendor/firmware` directory is absent.
- Distinguished collection-environment limitations (`iw` missing and Termux permission denials) from actual radio capability results.
- Omitted the device Wi-Fi MAC from repository notes.

### Files added/changed
- Added `research/DEVICE_WIFI_AUDIT_2026-12-25.md`.
- Updated `docs/PORTING_PLAN.md`.
- Updated `research/KNOWN_EVIDENCE.md`.
- Updated this journal.

### Git record
- Branch: `port/awdl-android`
- Device audit report commit: `58690deed8e7cd7c6004681ea149453f16d942c9`
- Plan, evidence, and journal updates are committed in the following commits in this work unit.

### Checks actually performed
- Parsed the report pasted by the user; collector itself completed and saved the output on the physical device.
- Re-read `AGENTS.md`, current progress journal, porting plan, and known evidence before repository edits.
- No new device command, build, monitor-mode test, frame transmission, or iPhone test was run.

### Findings / blockers / unknowns
- `wificond` running confirms the Android Wi-Fi framework service is active, not AWDL support.
- Qualcomm-related properties and multiple configuration directory names do not identify the active chipset.
- Unprivileged Termux could not inspect Netlink, `/proc/modules`, WifiService dump, or WLAN sysfs details; `iw` is absent.
- Active driver, firmware image/version, monitor/injection, action-frame TX/RX, channel scheduling, and AP concurrency remain unknown.
- The initial audit does not prove either support or lack of support for AWDL radio operations.

### Next action
Prepare a narrowly scoped, read-only KernelSU-assisted collection pass for active WLAN interface/driver/module and firmware mount metadata. Do not load modules, change radio settings, transmit frames, or modify system files. Continue source-level audit in parallel; do not claim AirDrop compatibility.
