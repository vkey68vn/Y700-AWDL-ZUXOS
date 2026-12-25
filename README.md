# Y700 AWDL for ZUXOS

Research and engineering project to investigate native Apple Wireless Direct Link (AWDL) and AirDrop interoperability on Lenovo Legion Y700 Gen 4 running ZUXOS.

## Target
- Device: Lenovo Legion Y700 Gen 4 (TB322FC)
- Platform: Android / ZUXOS
- Goal: native AirDrop discovery and bidirectional file transfer with Apple devices.
- Non-goal: replacing AirDrop with LocalSend, Quick Share, or another unrelated transfer protocol.

## Development policy
- Keep the default `main` branch as the stable project entry point.
- Implement work on `port/awdl-android`.
- No firmware flashing, partition changes, or kernel replacement as part of initial bring-up.
- Do not claim iPhone interoperability until tested on real Apple hardware.
- Record evidence, limitations, and reproducible test results.

## Current status
Initial repository bootstrap. No Android port or device-level interoperability has been validated yet.

See the development branch for architecture, research notes, and implementation scaffolding.
