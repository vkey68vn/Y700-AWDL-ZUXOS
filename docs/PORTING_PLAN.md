# Porting plan

## Phase 0 — repository and source audit
- [x] Create isolated development branch.
- [x] Record target and acceptance criteria.
- [x] Initial audit of OWL architecture, dependencies, maintenance status, and license.
- [x] Review relevant upstream macOS AWDL/Wi-Fi/Bluetooth patch and experiment/roadmap evidence.
- [x] Audit board-specific TB322FC Wi-Fi/AWDL source, chipset identity, firmware asset pins, driver design, and experiment records.
- [ ] Audit Android ZUXOS vendor WLAN source/configuration and identify the active Android driver interface.

## Phase 1 — radio feasibility (first engineering milestone)
- [x] Prepare a read-only device-side Wi-Fi inventory collector.
- [x] Collect an initial report from the current TB322FC ZUXOS build (unprivileged Termux pass).
- [x] Establish WCN7851 as the board-source chipset baseline from the upstream TB322FC source tree.
- [ ] Identify the active Android WLAN driver binding and loaded firmware image/version.
- [ ] Map Android Wi-Fi HAL, vendor driver, firmware, and exposed nl80211/private interfaces.
- [ ] Determine support for monitor/injection or equivalent management/action-frame TX/RX, channel changes/scheduling, and concurrent infrastructure connectivity.
- [ ] Produce a capability matrix with Android-specific evidence and gaps.
- [ ] Decide userspace-only versus KernelSU/vendor integration based on measured gaps, not assumptions.

## Phase 2 — AWDL userspace
- [ ] Isolate radio I/O behind an Android adapter.
- [ ] Port/build the AWDL engine for arm64-v8a, subject to GPL-3.0 compliance if OWL code is used.
- [ ] Add structured, privacy-safe diagnostics.
- [ ] Validate link establishment against a compatible Apple host.

## Phase 3 — AirDrop
- [ ] Implement discovery and service advertisement.
- [ ] Implement session negotiation, authentication, and encrypted transfer.
- [ ] Add Android consent UI and incoming/outgoing transfer lifecycle.
- [ ] Validate with a real iPhone/iPad.

## Phase 4 — release engineering
- [ ] Build reproducibly.
- [ ] Package APK and, only if needed, a removable KernelSU module.
- [ ] Test install, upgrade, disable, and uninstall.
- [ ] Publish SHA-256 hashes and a device test report.

## Acceptance criteria
A release is not called AirDrop-compatible until a real iPhone/iPad sees the Y700 in its native AirDrop picker and both directions complete with matching SHA-256 hashes. A Mac-host test alone is not sufficient.

## Current decision
The upstream TB322FC source tree identifies the target Wi-Fi chipset as Qualcomm WCN7851 and documents a working macOS Wi-Fi/AWDL implementation on this hardware. The remaining unknown is the installed Android ZUXOS driver/firmware interface, not the board's general chipset identity. The upstream UniXNU/macOS driver uses platform-specific PCIe, DMA, SMMU, WMI/HTT, and firmware handling; it is not an Android kernel module or APK and must not be transplanted wholesale.

The initial unprivileged Termux report remains useful only as an Android runtime snapshot. Its permission denials and missing `iw` do not prove that the radio lacks capabilities. Inspect Android vendor source/configuration and firmware package first. Use a narrowly scoped read-only KernelSU probe only for facts that cannot be established from source/package evidence. Do not change radio settings, load modules, flash, or modify partitions.
