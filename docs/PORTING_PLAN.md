# Porting plan

## Phase 0 — repository and source audit
- [x] Create isolated development branch.
- [x] Record target and acceptance criteria.
- [ ] Audit the macOS project patch and experiment notes relevant to AWDL.
- [ ] Audit OWL source, Android portability, dependencies, and license obligations.
- [ ] Identify the exact ZUXOS Wi-Fi chipset/driver/firmware interfaces from available device and source evidence.

## Phase 1 — radio feasibility
- [ ] Map Android Wi-Fi HAL, vendor driver, firmware, and exposed nl80211/private interfaces.
- [ ] Determine support for required management/action frames, channel changes/scheduling, and concurrent infrastructure connectivity.
- [ ] Produce a capability matrix with evidence and gaps.
- [ ] Decide userspace-only versus KernelSU/vendor integration based on measured gaps, not assumptions.

## Phase 2 — AWDL userspace
- [ ] Isolate radio I/O behind an Android adapter.
- [ ] Port/build the AWDL engine for arm64-v8a.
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
