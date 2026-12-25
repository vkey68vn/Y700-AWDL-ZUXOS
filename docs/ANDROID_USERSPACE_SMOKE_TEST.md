# Android userspace smoke test

## Purpose

Check whether the statically linked ARM64 musl userspace artifact can execute on the target Android 17 / TB322FC environment before building an APK wrapper.

This is a read-only smoke test. It verifies the bundled SHA-256 manifest and invokes only CLI help paths. It does not start owlyd, invoke the standalone radio engine, create TAP/monitor interfaces, alter IPv6 routes, change Wi-Fi channels, load/unload modules, or transmit frames.

## Inputs

Download the Actions artifact named `awdl-userspace-aarch64-musl` from:

https://github.com/vkey68vn/Y700-AWDL-ZUXOS/actions/runs/51746149036

Extract these four files into one directory on the tablet:

- `SHA256SUMS`
- `owly-aarch64-musl`
- `owlyd-aarch64-musl`
- `omdrop-owl-aarch64-musl`

Copy `scripts/smoke_test_android_userspace.sh` into that same directory.

## Run

From a host with ADB, push the extracted files and test script to a temporary directory, for example:

```sh
adb push <extracted-artifact-directory>/. /data/local/tmp/awdl/
adb push smoke_test_android_userspace.sh /data/local/tmp/awdl/
adb shell su -c 'sh /data/local/tmp/awdl/smoke_test_android_userspace.sh'
```

The script expects an ARM64 device, verifies every binary against `SHA256SUMS`, then runs:

- `owly --help`
- `owly standalone --help`
- `owlyd --help`

Expected final line:

```text
PASS: ARM64 ELF execution, checksum verification, owly CLI and standalone help.
```

## Interpretation

- **PASS** confirms the static ARM64 binaries can execute their CLI entry points on this Android build. It does not prove radio operation, AWDL link formation, AirDrop discovery, or file transfer.
- **Exec format error / permission denied / linker or syscall errors** should be captured verbatim; do not try to start the daemon or standalone engine as a workaround.
- No kernel module, firmware, partition, or Wi-Fi state change is part of this test.
