#!/usr/bin/env bash
# Build the AWDL userspace engine for Android arm64.
# This does NOT build or install a kernel module and does NOT touch device state.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="${WORK_DIR:-$ROOT/.work/awdl-userspace}"
OUT_DIR="${OUT_DIR:-$ROOT/out/awdl-userspace}"
UPSTREAM_REPO="${UPSTREAM_REPO:-https://github.com/t4t5/omdrop-owl.git}"
# Require an immutable upstream commit. Do not silently build an unpinned HEAD.
: "${OMDROP_OWL_REF:?Set OMDROP_OWL_REF to an exact upstream omdrop-owl commit SHA}"

REFERENCE_COMMIT="a2a898905e11b5d811f03465188704fbf7c881a6"
REFERENCE_RAW="https://raw.githubusercontent.com/Th0rgal/qualcomm-airdrop/${REFERENCE_COMMIT}/patches"
TARGET="aarch64-unknown-linux-musl"
SRC="$WORK_DIR/src/omdrop-owl"
PATCH_DIR="$WORK_DIR/patches"

mkdir -p "$WORK_DIR/src" "$WORK_DIR/toolchains/rustup" "$WORK_DIR/toolchains/cargo" "$PATCH_DIR" "$OUT_DIR"
export RUSTUP_HOME="$WORK_DIR/toolchains/rustup"
export CARGO_HOME="$WORK_DIR/toolchains/cargo"
export PATH="$CARGO_HOME/bin:$PATH"

if [[ ! -d "$SRC/.git" ]]; then
  git clone "$UPSTREAM_REPO" "$SRC"
fi
git -C "$SRC" fetch origin "$OMDROP_OWL_REF"
git -C "$SRC" checkout --detach "$OMDROP_OWL_REF"
git -C "$SRC" reset --hard "$OMDROP_OWL_REF"
git -C "$SRC" clean -fd

patches=(
  "0003-omdrop-owl-musl-renameat2.patch"
  "0004-omdrop-owl-android-standalone.patch"
  "0005-owly-mdns-periodic-reannounce.patch"
  "0006-owly-upload-speed-watchdog.patch"
)
for patch in "${patches[@]}"; do
  curl --fail --location --silent --show-error "$REFERENCE_RAW/$patch" -o "$PATCH_DIR/$patch"
  git -C "$SRC" apply --check "$PATCH_DIR/$patch"
  git -C "$SRC" apply "$PATCH_DIR/$patch"
done

if [[ ! -x "$CARGO_HOME/bin/cargo" ]]; then
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
    | sh -s -- -y --no-modify-path --default-toolchain stable --target "$TARGET"
fi
rustup target add "$TARGET"
CLANG_BIN="${CLANG_BIN:-$(command -v clang-18 || command -v clang)}"
AR_BIN="${AR_BIN:-$(command -v llvm-ar-18 || command -v llvm-ar)}"
: "${CLANG_BIN:?Install clang/LLVM before building}"
: "${AR_BIN:?Install llvm-ar before building}"

cd "$SRC"
CC_aarch64_unknown_linux_musl="$CLANG_BIN" \
CFLAGS_aarch64_unknown_linux_musl="--target=$TARGET" \
AR_aarch64_unknown_linux_musl="$AR_BIN" \
CARGO_TARGET_AARCH64_UNKNOWN_LINUX_MUSL_RUSTFLAGS="-C linker=rust-lld -C linker-flavor=ld.lld -C target-feature=+crt-static -C link-self-contained=yes" \
  cargo build --release --target "$TARGET" -p owly-cli -p owlyd -p omdrop-owl

for bin in owly owlyd omdrop-owl; do
  install -m 0755 "target/$TARGET/release/$bin" "$OUT_DIR/$bin-aarch64-musl"
done
(
  cd "$OUT_DIR"
  sha256sum *-aarch64-musl > SHA256SUMS
)
printf '\nBuilt userspace artifacts in %s\n' "$OUT_DIR"
printf 'Reference patches pinned to %s\n' "$REFERENCE_COMMIT"
printf 'omdrop-owl source pinned to %s\n' "$OMDROP_OWL_REF"
