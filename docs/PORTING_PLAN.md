# Porting plan

## Phase 0 — repository and source audit
- [x] Create isolated development branch.
- [x] Record target and acceptance criteria.
- [x] Initial audit of OWL architecture, dependencies, maintenance status, and license.
- [x] Review relevant upstream macOS AWDL/Wi-Fi/Bluetooth patch and experiment/roadmap evidence.
- [x] Audit board-specific TB322FC Wi-Fi/AWDL source, chipset identity, firmware asset pins, driver design, and experiment records.
- [x] Audit existing Android Qualcomm AWDL implementations and identify the strongest same-platform reference.
- [x] Identify the active Android ZUXOS WLAN driver interface and live PCI/firmware identity from the read-only KernelSU report.

## Phase 1 — radio feasibility (first engineering milestone)
- [x] Prepare a read-only device-side Wi-Fi inventory collector.
- [x] Collect an initial report from the current TB322FC ZUXOS build (unprivileged Termux pass).
- [x] Establish SM8750 / Qualcomm WLAN board-source baseline from the upstream TB322FC source tree; exact WCN7851/WCN7861 naming remains to be reconciled against the active PCI ID.
- [x] Identify a same-SoC Android AWDL reference with reported real-iPhone interoperability: `Th0rgal/qualcomm-airdrop` on SM8750 / `peach_v2` family.
- [x] Identify active Android WLAN binding and firmware family: PCI 17cb:110e, cnss_pci, qca_cld3_peach_v2, peach/amss20.bin (see research/ZUXOS_LIVE_WLAN_IDENTITY.md).
- [ ] Locate the exact ZUXOS qcacld/qca-wifi-host-cmn/fw-api source revision; no public Lenovo downstream qcacld source was found in this pass.
- [ ] Locate the exact qcacld/qca-wifi-host-cmn source revision and build configuration for the uploaded, byte-identical active ZUXOS module. The ELF confirms qcacld-3.0 source paths and 584 modversion CRC entries, but no source tag/Module.symvers is available yet.
- [ ] Match the reference patch's source base, vendor config fragments, structure sizes, modversion CRCs, and kernel ABI/KMI to the current running kernel.
- [ ] Map Android Wi-Fi HAL, vendor driver, firmware, and exposed nl80211/private interfaces.
- [ ] Determine support for monitor RX, raw Action/QoS Data TX, NDI concurrency, hardware ACK filtering, channel scheduling, and normal STA coexistence.
- [ ] Produce a capability matrix with Android-specific evidence and gaps.
- [ ] Decide userspace-only versus KernelSU/vendor integration based on measured gaps, not assumptions.

## Phase 2 — AWDL userspace
- [ ] Isolate radio I/O behind an Android adapter.
- [ ] Select/adapt an AWDL engine after radio feasibility is established; review OWL/omdrop licensing and dependencies.
- [x] Build the pinned upstream AWDL userspace tools for aarch64-unknown-linux-musl in CI (artifact produced; Android runtime compatibility still unverified).
- [ ] Validate the static binaries on Android 17 / TB322FC and integrate them into an Android service/APK.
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
The upstream TB322FC source tree identifies the target as SM8750 / elden and labels its WLAN component WCN7851; the exact marketing part number still needs confirmation from the live PCI ID because Android references disagree on WCN7851 versus WCN7861 naming for related `peach_v2` platforms.

A strong Android implementation reference now exists: `Th0rgal/qualcomm-airdrop` reports bidirectional native AirDrop with iPhone Air and iPhone 13 mini on an SM8750 Android 15 device using the Qualcomm `qca_cld3_peach_v2` driver family. Its design patches `qcacld-3.0` and `qca-wifi-host-cmn` to create concurrent NDI/monitor paths, route raw AWDL Action/QoS Data frames, and use WMI hardware RX filtering, while a userspace AWDL engine handles the protocol. This is a same-SoC/driver-family reference, not a drop-in binary or a verified Y700 port.

The reference test kernel is 6.6.46; the user's recorded ZUXOS kernel is 6.6.139-android15. ABI/KMI, config fragments, source tag, firmware and unload lifecycle must be matched exactly. A separate SM8750/peach_v2 monitor tooling report says its firmware did not radiate monitor-vdev TX and that runtime driver unload could hang. This conflicting evidence makes exact ZUXOS source/firmware identification mandatory before attempting any module change.

The saved Library `01_properties.txt` snapshot from 2026-12-22 identifies an OPlus/OnePlus software environment with underlying TB322FC attestation and a property pointing to `/vendor/lib/modules/qca_cld3_wlan.ko`. The saved `contents.xml` manifest lists a `wlan_gng` package and `peach` firmware assets. Neither artifact proves the active driver or firmware on the current ZUXOS installation. See `research/ANDROID_QUALCOMM_AWDL_REFERENCE_AUDIT.md`.

The read-only KernelSU report now resolves the live ZUXOS tuple: Android 17 build ZUXOS_2.5.10.031_261126, kernel 6.6.139, PCI 17cb:110e, cnss_pci, loaded qca_cld3_peach_v2, module SHA-256 0e41574c4135da55b65fe780f7303392575373f99a23f5ce918cef3e6f39fc9f, and firmware directory /vendor/firmware_mnt/image/peach with amss20.bin SHA-256 848a2f049ccfcdf4831a3983b19e2956830d094cf62c0e257f5ded4ed31120c1. This matches the active driver/firmware family used by the primary SM8750 Android AWDL reference. See research/ZUXOS_LIVE_WLAN_IDENTITY.md.

The public TB322FC kernel source found in this pass is a Linux 7.2.x mainline-derived tree (h0cheung/tb322fc-linux-kernel, default branch v7.2.8-elden) and the ArmadaOS project builds a unified Linux 7.2.6 kernel. Their published device tree and board integration are useful hardware references, but they do not provide the Android qcacld-3.0 / qca-wifi-host-cmn vendor source required to rebuild the active ZUXOS qca_cld3_peach_v2 module. A public LKML discussion also says no downstream tree covering TB322FC was known to the researcher at that time. Treat the Android vendor WLAN source base as a blocker, not as solved by the mainline tree.

The initial unprivileged Termux report remains useful only as an Android runtime snapshot. Its permission denials do not prove radio limitations. Next, resolve the current ZUXOS driver binding, firmware and ABI using source/package inspection and, only where source evidence is unavailable, a narrowly scoped read-only KernelSU inventory. Do not unload/load modules, alter radio settings, change firmware paths, flash, or modify partitions during this gate.


## Updated live-module binary findings — 2026-12-25

This section supersedes earlier statements above that the active module's vermagic was unknown.

- The uploaded root-level qca_cld3_peach_v2.ko on main was fetched and independently parsed. Its SHA-256 exactly matches the live-device module digest in research/ZUXOS_LIVE_WLAN_IDENTITY.md, proving it is byte-identical to the active module reported by the user.
- ELF metadata reports vermagic: 6.6.139-android15-8-maybe-dirty-4k SMP preempt mod_unload modversions aarch64.
- The ELF has 584 __versions entries and debug/source paths under vendor/qcom/opensource/wlan/qcacld-3.0.
- Monitor/management plumbing symbols are present, including __wlan_hdd_cfg80211_get_monitor_mode, dp_monitor_vdev_timer_start, nbuf_tx_mgmt, send_mgmt_cmd_tlv, and cfg80211_rx_mgmt_ext. These do not prove arbitrary AWDL Action/QoS Data TX/RX or STA coexistence.
- No srcversion entry, exact QWLAN_VERSIONSTR, matching source tag, build config, or Y700 Module.symvers has been established.
- The next gate remains obtaining the matching Android Qualcomm WLAN source/build outputs and comparing the 584 CRC entries and patch prerequisites. Do not replace/reload the stock module or mutate radio state based on static ELF inspection.


## Updated next steps after exact module symbol audit — 2026-12-25

The uploaded active WLAN module contains pre-existing Qualcomm monitor-mode lifecycle and RX/TX ring plumbing, management TX/RX, vendor Action-frame/OUI handling, and NAN/NDI data-path/concurrency functions. Treat these as reusable implementation surfaces, not proof that AWDL is already supported. NAN/NDI is a different protocol from AWDL. The next source diff should focus on the exact additions in the Android AWDL reference: concurrent NDI + monitor vdev policy/lifecycle, raw AWDL Action/QoS Data TX bridge, WMI RX MAC filtering, monitor RX descriptor/filter/ring integration, and STA coexistence/cleanup.

The uploaded module vermagic local-version suffix (`-maybe-dirty`) differs from the live kernel release suffix (`-g5d4cdf2ffe45-ab16023396`), despite sharing the 6.6.139 Android 15 4k base. The binary SHA-256 matches the live module report, but this does not establish compatibility with a separately built module. Obtain exact kernel build outputs / Module.symvers and source revision before patch/build decisions. No radio mutation or module replacement is authorized by this audit.


## Reference patch mapping — 2026-12-25

The exact active Y700 module has been mapped against the complete primary reference patches; see `research/Y700_REFERENCE_PATCH_MAPPING.md`. The stock binary already contains generic monitor lifecycle/rings, management TX/RX, Action/OUI, NAN/NDI and STA/NDI policy symbol families. The reference-specific integration still requiring source-level comparison is:
- concurrent NDI + radiotap monitor lifecycle and safe cleanup;
- raw AWDL Vendor Action / unassociated QoS Data WMA TX bridge;
- WMI hardware RX MAC filter and asynchronous P2P event path;
- DP monitor RX descriptor/TLV/filter/ring coexistence while preserving STA RX.

This narrows the likely engineering work but does not prove any of those paths are absent or broken in the stock binary. Do not implement from symbol names alone.

### Immediate blocker and next engineering sequence

1. Find the exact ZUXOS Android qcacld-3.0, qca-wifi-host-cmn and fw-api source revision or a trusted source package matching the live module.
2. Obtain the exact target kernel build outputs: `Module.symvers`, generated config, compiler/toolchain metadata and relevant structure definitions.
3. Compare all 584 CRC entries in the uploaded module against the target build exports; reconcile the reference's 1,209-entry CRC and structure-size checks in the correct source/config context.
4. Diff each reference hunk against the matching source and classify it as already present, required glue, conflicting code, or firmware-dependent.
5. Only then prepare a removable RAM-only test module and documented recovery path. No module replacement, unload/reload, radio mode/channel change, frame injection, firmware modification or flash is authorized by this audit.

The uploaded binary remains on `main`; all documentation work is confined to `port/awdl-android`.


## Phase 2 — userspace build scaffold started — 2026-12-25

The first implementation artifact is `scripts/build_awdl_userspace.sh`. It prepares the upstream `t4t5/omdrop-owl` engine for a static `aarch64-unknown-linux-musl` build and applies the Android standalone / musl compatibility patches from the pinned Qualcomm AirDrop reference commit `a2a898905e11b5d811f03465188704fbf7c881a6`.

The script deliberately requires `OMDROP_OWL_REF` to be an exact upstream commit SHA. It does not silently build a moving branch. It only builds userspace binaries and writes SHA-256 checksums; it does not build, load, or install a WLAN module, alter radio state, or flash the device.

This is a build scaffold, not a completed build. The upstream `omdrop-owl` source commit has not yet been pinned, and the script has not been executed in CI or on a build host. The next implementation step is to pin a reviewed upstream source commit, validate patch applicability, and run the arm64 build. Android APK integration and the Y700 radio adapter remain separate work items.


### Userspace source pin (2026-12-25)
- The OWL Rust workspace is now hosted at `t4t5/owly`; the former `t4t5/omdrop-owl` URL redirects to the separate Omdrop package repository and is not the Rust workspace.
- Pinned source: `t4t5/owly` commit `b611c3024924cf9fa20a048dfeaaafd3ce1e39c2`.
- Verified the exact source blobs targeted by the Android standalone patch: `crates/owly-awdl/src/frame.rs` = `95e80d79be93070fa78e6f7bc510fe691f4934f9`; `crates/owly-awdl/src/node.rs` = `48050e23b352368e86415e853be58d5c4aa48faa`. These match the patch's recorded preimage hashes, so the core AWDL patch is aligned to this source revision.
- Updated `scripts/build_awdl_userspace.sh` to clone `t4t5/owly` and default to this immutable full commit SHA. The four reference patches remain pinned to reference commit `a2a898905e11b5d811f03465188704fbf7c881a6`.
- This is source/patch alignment, not a successful build. Patch application and cross-compilation still need execution in a Linux ARM64 build environment.


### CI build path — 2026-12-25
Added `.github/workflows/build-awdl-userspace.yml` to build the pinned userspace engine on Ubuntu 24.04 and publish the arm64-musl binaries plus SHA-256 manifest as a 14-day Actions artifact. It runs on workflow dispatch or relevant branch pushes. The workflow has been committed but has not yet been executed; no build result is claimed.


### First CI attempt — 2026-12-25
The first GitHub Actions run was created for commit `5a3aeb583a231db1b838129e4a2e6f8f87c49726`, but failed before any job steps started (runner ID 0; empty step list). This is an infrastructure/workflow-start failure, not a compiler or patch-application result. The job log endpoint returned no retained log payload. The build remains unverified.


### Patch-compatible OWL source pin correction — 2026-12-25
The first CI execution reached the patch stage and exposed a mixed-base issue in the reference patch series. Patch 0004's CLI hunks target the owly-cli file blobs from commit edc8ac6062b2348d6c9c1b8c1cc86b6ae121ccd8, while its AWDL node hunk targets the node blob introduced/present at 658980a647696bdc45ac92e106f83fd9234517fe. The latter commit contains all nine relevant source-file preimages used by patches 0003–0006: airdrop.rs, main.rs, staging.rs, mdns.rs, proto/mdns.rs, receiver.rs, sender.rs, frame.rs and node.rs. Therefore the build pin is moved from b611c3024924cf9fa20a048dfeaaafd3ce1e39c2 to 658980a647696bdc45ac92e106f83fd9234517fe, which is the exact patch-compatible OWL source snapshot. This is a source compatibility correction, not a rollback to an arbitrary older release. The script now defaults to the canonical https://github.com/t4t5/owly.git URL and this immutable commit. CI patch application and compilation still need to run.


### First successful userspace CI build — 2026-12-25
- Workflow run: 51746149036 (success), commit 61a2c1c8ef7e15e46af32810a25ed2e0d928313c.
- All four pinned reference patches applied and the Rust release build completed for aarch64-unknown-linux-musl.
- Uploaded artifact: awdl-userspace-aarch64-musl, artifact ID 17832941397, 10,016,987 bytes; ZIP SHA-256 1aee2aa0d930407639787e9770fab68da8836078ec6d20dfd11188c0eb692dd9. Retention through 2027-01-08.
- Artifact contains three executable outputs (owly, owlyd, omdrop-owl) and SHA256SUMS. This is a successful Linux ARM64 musl userspace build, not an Android APK and not yet verified on the Y700. No radio driver, kernel, firmware, or device state was changed.


### Android runtime smoke-test gate — 2026-12-25
A non-mutating device smoke test is prepared at scripts/smoke_test_android_userspace.sh with instructions in docs/ANDROID_USERSPACE_SMOKE_TEST.md. It checks ARM64 architecture, validates the three artifact binaries against SHA256SUMS, and invokes only owly/standalone/owlyd help paths. It does not start radio services or alter interfaces/routes/channels. The script passed host-side POSIX shell syntax validation; it has not yet been executed on TB322FC. APK integration remains gated on this Android execution result and on the separate Qualcomm radio backend/source-ABI work.
