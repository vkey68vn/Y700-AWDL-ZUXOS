# Porting plan

## Phase 0 — repository and source audit
- [x] Create isolated development branch.
- [x] Record target and acceptance criteria.
- [x] Initial audit of OWL architecture, dependencies, maintenance status, and license.
- [x] Review relevant upstream macOS AWDL/Wi-Fi/Bluetooth patch and experiment/roadmap evidence.
- [ ] Complete a file-level audit of the AWDL-related upstream implementation and identify reusable protocol logic.
- [ ] Identify the exact ZUXOS Wi-Fi chipset/driver/firmware interfaces from device and source evidence.

## Phase 1 — radio feasibility (first engineering milestone)
- [x] Prepare a read-only device-side Wi-Fi inventory collector.
- [x] Collect an initial report from the current TB322FC ZUXOS build (unprivileged Termux pass).
- [ ] Identify active WLAN interface, exact chipset/driver, and firmware image/version.
- [ ] Map Android Wi-Fi HAL, vendor driver, firmware, and exposed nl80211/private interfaces.
- [ ] Determine support for monitor/injection or equivalent management/action-frame TX/RX, channel changes/scheduling, and concurrent infrastructure connectivity.
- [ ] Produce a capability matrix with evidence and gaps.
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
Do not begin by copying OWL wholesale. Its archived GPL-3.0 code expects active monitor mode/frame injection, Linux Netlink/libpcap/libnl integration, and cannot keep a concurrent AP connection. First prove the Android Wi-Fi driver can satisfy AWDL radio requirements; then choose the smallest compliant protocol-core port.

A generic Qualcomm packet-monitor vendor command, where implemented, is only a capture path that forwards selected frames to a monitor interface. It is not evidence of arbitrary frame injection or AWDL support. The actual ZUXOS driver/firmware must be inspected.

The first physical-device audit is documented in `research/DEVICE_WIFI_AUDIT_2026-12-25.md`. It confirms `wificond` is running and Qualcomm-related properties/configuration candidates exist, but the unprivileged Termux process cannot inspect Netlink, `/proc/modules`, Wi-Fi service dumps, or WLAN sysfs details; `iw` is also absent. These access/tooling gaps do not establish radio capability or incapability. Next step is a narrowly scoped read-only KernelSU-assisted inventory of active interface/driver/module/firmware mount metadata.
