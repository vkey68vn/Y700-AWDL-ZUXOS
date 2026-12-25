# Port progress journal

## 2026-12-25 — Repository bootstrap and working rules

### Objective
Create the initial project foundation for investigating native AWDL/AirDrop on Lenovo Y700 Gen 4 TB322FC running ZUXOS.

### Work completed
- Created the initial repository README on `main`.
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
