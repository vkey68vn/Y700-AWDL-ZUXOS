#!/system/bin/sh
# Safe Android runtime smoke test for the static AWDL userspace artifact.
# This script only verifies hashes and invokes CLI help; it does NOT start
# owlyd, create interfaces, alter routes, change Wi-Fi state, or transmit frames.
set -eu

HERE="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
cd "$HERE"

fail() { echo "FAIL: $*" >&2; exit 1; }
[ "$(uname -m)" = "aarch64" ] || fail "expected aarch64, got $(uname -m)"

command -v sha256sum >/dev/null 2>&1 || fail "sha256sum is unavailable"
[ -f SHA256SUMS ] || fail "SHA256SUMS is missing"

for f in owly-aarch64-musl owlyd-aarch64-musl omdrop-owl-aarch64-musl; do
  [ -f "$f" ] || fail "missing $f"
  chmod 0755 "$f"
done

sha256sum -c SHA256SUMS

# These help paths parse CLI arguments and exit before any radio or D-Bus work.
./owly-aarch64-musl --help >/dev/null
./owly-aarch64-musl standalone --help >/dev/null
./owlyd-aarch64-musl --help >/dev/null

echo "PASS: ARM64 ELF execution, checksum verification, owly CLI and standalone help."
echo "No AWDL interface, route, channel, driver, firmware or radio state was changed."
