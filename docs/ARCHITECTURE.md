# Architecture and feasibility gates

## Product requirement
The target is genuine Apple AWDL/AirDrop interoperability, not a generic nearby-file-transfer substitute. Success requires a real iPhone/iPad to discover the Y700 in the native AirDrop picker and complete authenticated transfers in both directions.

## Proposed layers

1. **Radio/driver adapter** — determine what the shipping ZUXOS Wi-Fi driver and firmware expose. AWDL needs coordinated channel operation and suitable 802.11 management/action-frame handling; ordinary Wi-Fi connectivity alone is insufficient.
2. **AWDL engine** — evaluate a portable userspace implementation (OWL is an investigation candidate). Keep platform-specific radio I/O behind an adapter so Android integration does not contaminate protocol code.
3. **Discovery and identity** — BLE-assisted discovery where required, Bonjour/mDNS service advertisement, peer identity and AirDrop service negotiation.
4. **AirDrop session and transfer** — implement the required Apple-compatible negotiation, authentication, encryption, and transfer semantics. Do not label partial protocol emulation as AirDrop.
5. **Android integration** — privileged/root daemon only where required by measured platform restrictions; APK for consent, status, incoming-transfer handling, and diagnostics.
6. **Installer/rollback** — package changes as a removable KernelSU module if root integration proves necessary. No boot/vendor partition modification in the initial phase.

## Feasibility gates

- **G0 — Source and licensing:** audit candidate implementations and dependencies before copying or adapting code.
- **G1 — Radio capability:** establish whether the ZUXOS driver/firmware can perform the required AWDL operations. If not, document the exact missing interface before considering kernel/vendor changes.
- **G2 — AWDL link:** demonstrate peer discovery and a stable AWDL link with a compatible Apple host.
- **G3 — AirDrop service:** demonstrate native AirDrop discovery from an actual iPhone/iPad.
- **G4 — Transfer:** verify send and receive, file integrity (SHA-256), cancellation, and failure recovery.
- **G5 — Packaging:** install/uninstall cleanly on TB322FC without altering the Android boot chain.

## Security boundaries
- Never accept files silently. Require explicit user consent.
- Keep private keys and pairing material out of logs.
- Validate filenames, paths, sizes, and archive/content types.
- Restrict daemon privileges and document every privileged operation.
- Preserve a one-step disable/uninstall path.
