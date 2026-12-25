# Known evidence and limitations

## Upstream macOS project
Reference project: https://github.com/chenyuhao0628/legion-y700-gen4-macos

Relevant upstream material identified for review:
- `patches/v0.15.0-elden/06-wifi-bt-usb-dp-gpu.patch`
- `config/roadmap.toml`
- `config/experiments.jsonl`

Previously reported upstream experiment evidence indicates bidirectional AWDL with a Mac host. This is not evidence of iPhone-to-Android AirDrop compatibility.

The upstream roadmap's AirDrop item was still marked in progress, with byte-for-byte transfer verification remaining an acceptance requirement.

## Candidate implementation
OWL: https://github.com/seemoo-lab/owl

OWL is an investigation candidate for portable AWDL userspace code. Android buildability, radio-driver compatibility, protocol coverage, and license obligations have not yet been audited in this repository.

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
