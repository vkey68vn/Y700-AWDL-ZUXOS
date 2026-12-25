# Port progress journal

## 2026-12-25 — Repository bootstrap and working rules

### Objective
Create the initial project foundation for investigating native AWDL/AirDrop on Lenovo Y700 Gen 4 TB322FC running ZUXOS.

### Work completed
- Created the initial project README on `main`.
- Created isolated development branch `port/awdl-android`.
- Added architecture, porting plan, known upstream evidence, and changelog documentation.
- Added mandatory Markdown-first working rules in `AGENTS.md`.

### Files added
- `AGENTS.md`
- `docs/ARCHITECTURE.md`
- `docs/PORTING_PLAN.md`
- `research/KNOWN_EVIDENCE.md`
- `CHANGELOG.md`

### Git record
- Repository: `vkey68vn/Y700-AWDL-ZUXOS`
- Working branch: `port/awdl-android`
- Bootstrap commit before source audit: `fff29ccc5d0dfe748f27d6791db06886f9f2197c`

### Validation
- Confirmed initial branch and handoff files exist.
- No Android build, AWDL runtime test, or iPhone interoperability test was performed.

## 2026-12-25 — Initial OWL and upstream source audit

### Objective
Determine whether OWL can be used as the direct Android port base and identify the first technical gate.

### Work performed
- Reviewed OWL repository metadata, README, CMake setup, source layout, and daemon layout.
- Reviewed the upstream macOS roadmap, experiment notes, and relevant Wi-Fi/Bluetooth patch.
- Updated the porting plan to make radio-driver feasibility the first engineering milestone.

### Findings
- OWL is archived and marked no longer maintained by its own README.
- OWL is GPL-3.0 licensed; reuse/derivative distribution must comply with that license.
- OWL requires active monitor mode and frame injection, plus libpcap/libev/libnl and Linux Netlink integration.
- OWL documents no concurrent AP connection: it takes exclusive use of the Wi-Fi interface for AWDL.
- OWL separates platform-independent AWDL logic in `src/` from platform-specific I/O and network integration in `daemon/`.
- Upstream macOS WCN7851/WCN7861 work is hardware reference, not an Android driver interface.

## 2026-12-25 — Read-only ZUXOS Wi-Fi audit tooling

### Objective
Prepare a safe way to collect runtime WLAN metadata without changing the tablet's radio state or boot/vendor partitions.

### Work performed
- Added a Termux-compatible read-only inventory script and guide.
- Reviewed Qualcomm vendor monitor API documentation and recorded its limits.
- No monitor mode was enabled and no frames were transmitted.

## 2026-12-25 — First physical TB322FC Wi-Fi audit received

### Objective
Interpret the unprivileged Termux report without treating permission failures as hardware limitations.

### Work performed
- Recorded Android 17 and kernel `6.6.139-android15-8-g5d4cdf2ffe45-ab16023396-4k`.
- Recorded `wificond` running, Qualcomm-related properties/configuration candidates, and firmware mount property pointing to `sde6`.
- Recorded missing `iw` and Termux denials for Netlink, WifiService, and `/proc/modules`.
- Omitted the Wi-Fi MAC from project notes.

### Findings
- The Termux report is a limited runtime snapshot. It did not identify the active driver or prove AWDL radio capability either way.

## 2026-12-25 — Upstream TB322FC Wi-Fi/AWDL source-tree audit

### Objective
Use the already shared board-specific source tree to establish hardware identity and extract existing Wi-Fi/AWDL implementation evidence before requesting further device-side work.

### Work performed
- Re-read `AGENTS.md`, progress journal, porting plan, and known evidence before edits.
- Inspected the upstream repository at commit/tree `4cd76d7f7f50146ddaf317ee4fb829fd38d91809`.
- Reviewed `boards/elden/board.toml`, `boards/elden/elden.dts`, `config/elden_config.toml`, Wi-Fi patch sections in `06-wifi-bt-usb-dp-gpu.patch`, README, performance notes, and AWDL-related experiment records.
- Established WCN7851 as the board-source Wi-Fi chipset baseline and WCN7861 as the Bluetooth companion.
- Identified firmware asset names/hashes and the board-specific UniXNU Wi-Fi implementation architecture.
- Reviewed upstream experiment #29/#49/#58/#62: AWDL interface and Mac-host AirDrop evidence; experiment #58 explicitly reports bidirectional native AirDrop with a host Mac.
- Recorded that macOS driver internals cannot be transplanted directly into Android and that iPhone-to-Android remains unproven.

### Files added/changed
- Added `research/UPSTREAM_TB322FC_WIFI_AWDL_SOURCE_AUDIT.md`.
- Updated `docs/PORTING_PLAN.md`.
- Updated `research/KNOWN_EVIDENCE.md`.
- Updated this journal.

### Git record
- Branch: `port/awdl-android`
- Source audit report commit: `9fe8586fb2d3502ee0c7ea88116691f66b925efc`
- Plan, evidence, and journal updates follow in this work unit.

### Checks actually performed
- Read upstream GitHub tree and board/source/config/patch/experiment content.
- Inspected Wi-Fi patch hunks for WMI/HTT setup, datapath, AWDL-aware polling, and station power-save handling.
- No device commands, Android build, monitor-mode test, frame transmission, or iPhone test were run.

### Findings / blockers / unknowns
- Board-source baseline is Qualcomm WCN7851 Wi-Fi 6; WCN7861 is Bluetooth.
- Upstream macOS source has a mature board-specific Wi-Fi driver and reports AWDL plus bidirectional AirDrop with a Mac host.
- The upstream driver is UniXNU/macOS-specific and cannot be dropped into an Android APK.
- Exact active ZUXOS Android WLAN driver binding, firmware image/version, and vendor API capabilities remain unknown.
- Native iPhone-to-Android AirDrop remains unverified.

### Next action
Inspect the Android ZUXOS vendor source/configuration and firmware package for WCN7851 driver binding, firmware naming, and exposed control paths. Only if source/package evidence cannot establish runtime binding should we ask for a narrow read-only KernelSU probe. No more broad unprivileged Termux collection is needed. No radio mutation, module loading, flashing, or partition changes.


## 2026-12-25 — Android Qualcomm AWDL reference audit

### Objective
Find a proven Android AWDL implementation on the same SM8750 / Qualcomm `peach_v2` WLAN family and determine whether its architecture can be adapted to TB322FC ZUXOS.

### Work performed
- Re-read `AGENTS.md`, `logs/PORT_PROGRESS.md`, `docs/PORTING_PLAN.md`, `research/KNOWN_EVIDENCE.md`, and the upstream TB322FC source audit before editing.
- Inspected `Th0rgal/qualcomm-airdrop` README, AWDL specification, handoff, and its SM8750 `qcacld-3.0` / `qca-wifi-host-cmn` patch series.
- Recorded the reported Motorola Razr 60 Ultra SM8750 test results: concurrent normal Wi-Fi and AWDL, native AirDrop with iPhone Air and iPhone 13 mini, bidirectional transfer, and matching SHA-256 receipt. These are upstream claims, not Y700 test results.
- Extracted the architecture: concurrent NDI + radiotap monitor vdevs, WMI hardware RX MAC filter, raw AWDL Action/QoS Data TX bridge, monitor/STA datapath coexistence, and userspace AWDL engine.
- Cross-checked `cyan-lamp/OPAirDrop` and `spiral009/aviumui-wlan-tools`; found conflicting reports about peach-family chipset naming and monitor-vdev TX behavior.
- Searched the user's Library. `01_properties.txt` (2026-12-22) describes an OPlus/OnePlus software environment with TB322FC attestation and a property pointing to `/vendor/lib/modules/qca_cld3_wlan.ko`. `contents.xml` lists a `wlan_gng` package and `peach` firmware assets. Neither proves the active WLAN module/firmware on current ZUXOS.
- Updated the port plan, known evidence, upstream source audit, and added a dedicated Android Qualcomm reference audit.

### Files added/changed
- Added `research/ANDROID_QUALCOMM_AWDL_REFERENCE_AUDIT.md`.
- Updated `docs/PORTING_PLAN.md`.
- Updated `research/KNOWN_EVIDENCE.md`.
- Updated `research/UPSTREAM_TB322FC_WIFI_AWDL_SOURCE_AUDIT.md`.
- Updated this journal.

### Git record
- Repository: `vkey68vn/Y700-AWDL-ZUXOS`
- Branch: `port/awdl-android`
- Reference audit commit: `f4b699f78ba8ea4cb2093dba8a3d133e3792e6fe`
- Port plan commit: `30cc903b97304cf0102799fa17a02aefc6545802`
- Known evidence commit: `4b5a83722d498ab27bf93f4834b607a978ea661e`
- Upstream source audit caveat commit: `54ecee3fd0348795926ba74806fb5efc4c9a0cbe`

### Checks actually performed
- Inspected upstream GitHub documentation and patch source for the same SM8750 / `peach_v2` family.
- Searched and read saved Library evidence from the prior Android environment and firmware manifest.
- No code was copied or compiled.
- No Y700 module was loaded/unloaded; no radio mode/channel changed; no firmware or partition modified.
- No physical Y700 AWDL or iPhone AirDrop test was run.

### Findings / blockers / unknowns
- A strong same-SoC Android AirDrop implementation reference exists; it is materially more useful than trying to port the macOS driver directly.
- The upstream reference's kernel (6.6.46) does not match the user's recorded ZUXOS kernel (6.6.139); no prebuilt module can be assumed compatible.
- Another SM8750 `peach_v2` project reports monitor capture but no radiated monitor TX and warns that `rmmod` can hang. Driver/firmware build differences are decisive.
- Chipset naming WCN7851 vs WCN7861 is inconsistent across the available `peach_v2` sources. The live PCI ID and active driver/firmware tuple must decide.
- The saved Library properties snapshot is an OPlus/OnePlus environment, not the current ZUXOS runtime.

### Next action
Resolve the active WLAN module, version, PCI ID/modalias, firmware identity, and source/ABI for the current ZUXOS installation using source/package inspection first. If unavailable, prepare one narrowly scoped read-only KernelSU inventory. Do not unload/load modules, change monitor mode/channel, replace firmware, flash, or modify partitions.


## 2026-12-25 — Narrow ZUXOS WLAN identity probe prepared

### Objective
Prepare one minimal, root-read-only inventory to identify the WLAN module, driver binding, PCI ID, and firmware assets on the currently installed ZUXOS build after the unprivileged collection was blocked by permissions.

### Work performed
- Re-read the existing collector and audit guide before adding a separate probe.
- Added `scripts/collect_zuxos_wlan_identity.sh`.
- The probe reads selected build properties, kernel release, WLAN-related loaded modules and sysfs metadata, Qualcomm PCI IDs/modalias, installed WLAN/QCA module hashes/version strings, and `peach` firmware asset paths/hashes.
- Explicitly excludes MAC addresses, SSIDs, IP addresses, and full dmesg/logcat.
- Added a guide with one invocation command and the exact report path.
- No changes were made to the original unprivileged collector.

### Files added/changed
- Added `scripts/collect_zuxos_wlan_identity.sh`.
- Updated `docs/WIFI_AUDIT_GUIDE.md`.
- Updated this journal.

### Git record
- Repository: `vkey68vn/Y700-AWDL-ZUXOS`
- Branch: `port/awdl-android`
- Initial script commit: `4b393c463aa1b4bd57e9bd922cafe99cb3620c98`
- Script QCA-module scan fix: `d3ea37b230d9eaf422a841b07e56d5f109f75cce`
- Script report-permission fix: `746178d726be973c2d624092a74f60fc769be76d`
- Guide commit: `0fc2ea0825eef848f05aef8a1ae9fc464e441259`

### Checks actually performed
- Reviewed the existing broad collector and guide.
- Reviewed the new script source and corrected its module scan to include both `*wlan*.ko` and `*qca*.ko`.
- No Android device execution or shell syntax test was performed in this environment.
- No radio, module, firmware, kernel, or partition state was changed.

### Findings / blockers / unknowns
- The existing unprivileged Termux report cannot reveal the active module or PCI ID.
- The saved OPlus/OnePlus Library snapshot is not the current ZUXOS runtime and cannot substitute for this identity probe.
- Current ZUXOS module/source/firmware identity remains unknown until the one-time probe is run.

### Next action
If needed, copy the script to `/sdcard/Download/collect_zuxos_wlan_identity.sh` and run `su -c 'sh /sdcard/Download/collect_zuxos_wlan_identity.sh'` once. Share `/sdcard/Download/y700-zuxos-wlan-identity.txt` after reviewing it. No other audit or radio test is requested at this stage.


## 2026-12-25 — Live ZUXOS WLAN identity resolved

### Objective
Use the user's one-time read-only KernelSU report to identify the exact active ZUXOS WLAN driver, PCI identity, firmware family, and update the source-compatibility gate.

### Work performed
- Parsed the user-supplied report from ZUXOS build `TB322FC_ZUXOS_2.5.10.031_261126`, Android 17, kernel `6.6.139-android15-8-g5d4cdf2ffe45-ab16023396-4k`.
- Confirmed `wlan0` PCI device `17cb:110e`, bound to `cnss_pci`.
- Confirmed loaded module `qca_cld3_peach_v2` and recorded its installed module SHA-256.
- Confirmed firmware family under `/vendor/firmware_mnt/image/peach/` and recorded hashes for `amss20.bin`, `phy_ucode20.elf`, `aux_ucode20.elf`, `bdwlan.elf`, and `regdb.bin`.
- Matched the live module/firmware family to the primary SM8750 Android AWDL reference at the driver-family level.
- Corrected the plan: the live WLAN identity collection gate is complete; source revision/KMI and actual frame capability remain open.
- Did not request another broad device audit.

### Files added/changed
- Added `research/ZUXOS_LIVE_WLAN_IDENTITY.md`.
- Updated `docs/PORTING_PLAN.md`.
- Updated `research/KNOWN_EVIDENCE.md`.
- Updated this journal.

### Git record
- Repository: `vkey68vn/Y700-AWDL-ZUXOS`
- Branch: `port/awdl-android`
- Identity report commit: `9cbd21de35cc68b87b08bfee1ab1d1b8cb995b0e`
- Port plan commit: `e7d5407dae96fb88a864882fe654aa4514153958`
- Known evidence commit: `1046523ab9d173501152794f8f7eacee3d2f4ca0`

### Checks actually performed
- Parsed the full user-supplied read-only identity report.
- Confirmed the report itself states no interface, channel, module, firmware, or partition state was changed.
- Recorded exact PCI ID, bound driver, loaded module name/path/hash, kernel/build fingerprint, and firmware hashes.
- No device-side command was run by the assistant.
- No module was loaded/unloaded, no radio mode/channel changed, no firmware/partition modified, no Android build, and no AirDrop test was performed.

### Findings / blockers / unknowns
- Current ZUXOS WLAN tuple is definitively `PCI 17cb:110e + cnss_pci + qca_cld3_peach_v2 + peach firmware`.
- This is a direct driver-family/firmware-family match to the primary SM8750 Android AWDL reference.
- It does not establish patch ABI compatibility: current kernel 6.6.139 differs from reference test kernel 6.6.46.
- Module `vermagic`, `srcversion`, embedded `QWLAN_VERSIONSTR`, qcacld/qca-wifi-host-cmn source base, KMI/config, and exact reference patch base are still unknown.
- Monitor RX/TX, raw AWDL Action/QoS TX, NDI concurrency, channel scheduling, and STA coexistence have not been tested on Y700.
- Native iPhone AirDrop on Y700 remains unverified.

### Next action
Inspect the primary reference repository's exact source commits and patch prerequisites; locate matching Lenovo/ZUXOS kernel/vendor source or package metadata; derive a source-level compatibility matrix and patch plan. Do not use the reference prebuilt module or run radio mutations. `main` remains untouched.


## 2026-12-25 — Reference patch deep review and Android source availability

### Objective
Assess the primary SM8750 AWDL reference patch at integration level and find a public TB322FC kernel source suitable for matching the active ZUXOS Qualcomm WLAN module.

### Work performed
- Re-read project rules and the current porting journal before edits.
- Fetched the primary reference HANDOFF and patches 0001/0002, plus its latest main commit metadata.
- Confirmed the reference handoff's stock driver version 5.2.1.114E and tested kernel 6.6.46; it reports concurrent STA/AWDL and native iPhone AirDrop with bidirectional SHA-256 verification on a Razr 60 Ultra.
- Identified cross-layer patch requirements: HDD NDI/monitor vdev lifecycle, WMA TX bridge and WMI RX MAC filter, P2P event handling, DP monitor ring/filter offsets, netdevice synchronization/cleanup, and a separate owly standalone userspace engine.
- Recorded reference ABI gates: vendor config fragments, structure-size assertions, and 1,209 module-version CRCs. This reinforces that the Y700 kernel 6.6.139 cannot safely use the reference prebuilt module.
- Inspected the reference latest commit a2a898905e11b5d811f03465188704fbf7c881a6; its channel-6 default change is specific to the reference's cross-band DBS/EAPOL issue and is not applied to Y700.
- Inspected public h0cheung/tb322fc-linux-kernel branches and ArmadaOS-Freedom TB322FC kernel package/source directories. These expose mainline-derived Linux 7.2.x kernel/board sources but no qcacld-3.0 or qca-wifi-host-cmn Android vendor source.
- Recorded a public LKML statement that no TB322FC downstream source tree was known to the researcher at that time; this is not proof no later/private release exists.
- Updated research audit, known evidence, port plan, and this journal.

### Files changed
- Updated research/ANDROID_QUALCOMM_AWDL_REFERENCE_AUDIT.md.
- Updated research/KNOWN_EVIDENCE.md.
- Updated docs/PORTING_PLAN.md.
- Updated this journal.

### Git record
- Repository: vkey68vn/Y700-AWDL-ZUXOS
- Branch: port/awdl-android
- Reference patch audit commit: d6f6f08ffc9518c341ec9f30514de6cbeff381a1
- Source availability evidence commit: 88429ac9be6ec2403d72c008f8f2bed20d8aea3f
- Port plan blocker update commit: e933b8368d79f43795b15e59775dc43e2bf5d1c5
- Journal update commit: this commit

### Checks actually performed
- Reviewed reference handoff, patches 0001/0002, and latest upstream commit metadata.
- Inspected public TB322FC kernel repo metadata/branches and ArmadaOS kernel package/out-of-tree source listings.
- No source was built or patched; no Y700 module/radio operation was attempted.
- No device firmware, kernel, or partition was modified.
- No native AirDrop/iPhone test was run on Y700.

### Findings / blockers / unknowns
- Y700 has an exact PCI ID and active module-family match with the reference (17cb:110e / qca_cld3_peach_v2) and matching peach firmware family.
- Reference source is a strong candidate, but its kernel/driver ABI is not portable as a prebuilt to Y700 6.6.139.
- The public TB322FC mainline-derived kernel tree does not include the proprietary Android qcacld WLAN stack required for a direct source rebuild.
- Current Y700 module vermagic, srcversion, QWLAN_VERSIONSTR, KMI CRC set, exact source tag and source base remain unknown.
- Monitor RX/TX, AWDL Action/QoS frame TX, NDI concurrency, channel scheduling, and STA coexistence remain untested on Y700.

### Next action
Search for an exact Android vendor WLAN source package or matching qcacld source release for the active ZUXOS build. If none is publicly available, the next practical route is to extract only read-only module metadata and compare the installed module's exported symbols/strings against reference source artifacts, then determine whether a clean rebuild is possible. Do not flash, replace firmware, unload/reload stock WLAN, or mutate radio state. main remains untouched.


## 2026-12-25 — Exact live WLAN module ELF audit

### Objective
Inspect the exact active ZUXOS WLAN module uploaded by the user and resolve its binary identity and available AWDL-relevant driver symbols without changing the device.

### Work performed
- Located root-level qca_cld3_peach_v2.ko uploaded on repository main in commit cdbff47093d6845ccf9d22614ebbd1e4e94554de. The development branch port/awdl-android was not modified by the upload.
- Fetched and decoded the full binary (20,170,464 bytes) and parsed ELF64/AArch64 metadata, section table, .modinfo, symbol table, and __versions.
- Calculated SHA-256 independently: 0e41574c4135da55b65fe780f7303392575373f99a23f5ce918cef3e6f39fc9f, exactly matching the active module hash in the user's live KernelSU report.
- Extracted vermagic 6.6.139-android15-8-maybe-dirty-4k SMP preempt mod_unload modversions aarch64, module dependencies, 584 modversion CRC entries, and source path strings for Qualcomm qcacld-3.0.
- Identified monitor/management-related symbols including __wlan_hdd_cfg80211_get_monitor_mode, dp_monitor_vdev_timer_start, nbuf_tx_mgmt, send_mgmt_cmd_tlv, and cfg80211_rx_mgmt_ext.
- Recorded the findings and limitations in the live WLAN identity report.

### Files changed
- Updated research/ZUXOS_LIVE_WLAN_IDENTITY.md.
- Updated docs/PORTING_PLAN.md.
- Updated this journal.

### Git record
- Repository: vkey68vn/Y700-AWDL-ZUXOS
- Working branch: port/awdl-android
- Binary upload remains on main; no changes were made to main by this work unit.
- Module audit report commit: 3e158554234f109312cf97db806ddc97c8f59ac8
- Port plan update commit: 03ba4890b7dee2c7d788a128d8141f7d3f5919f9

### Checks actually performed
- Full binary fetch and base64 decode completed.
- ELF header, sections, module metadata, symbol table, and version table parsed.
- SHA-256 matched the device-reported active module hash exactly.
- No binary execution, module load/unload, radio-mode/channel change, firmware replacement, flash, partition change, Android build, or AirDrop test was performed.

### Findings / blockers / unknowns
- Uploaded module is byte-identical to the active Y700 WLAN module.
- Its vermagic release matches the current 6.6.139 Android kernel release string.
- The module contains monitor and management-frame plumbing, but static symbol presence does not prove arbitrary AWDL frame TX/RX, monitor-vdev behavior, channel scheduling, NDI concurrency, or STA coexistence.
- The ELF contains 584 __versions entries; no matching Y700 Module.symvers or exact qcacld/qca-wifi-host-cmn source revision is available yet.
- No srcversion field was found in .modinfo; exact QWLAN_VERSIONSTR and source tag remain unresolved.

### Next action
Find the matching ZUXOS Android Qualcomm WLAN source/build configuration or a trusted matching kernel Module.symvers output, then compare the reference patch's source prerequisites and ABI CRCs. Keep the stock module untouched; do not perform monitor-mode or raw-frame tests until a safe rollback plan exists. Native iPhone AirDrop on Y700 remains unverified.


## 2026-12-25 — Deeper monitor / NAN / NDI symbol audit

### Objective
Determine how much of the Qualcomm AWDL reference's low-level radio plumbing already exists in the exact active Y700 WLAN module.

### Work performed
- Re-read `AGENTS.md`, the current journal, porting plan, known evidence, and live module report before edits.
- Re-parsed the uploaded ELF symbol table and filtered monitor, management-frame, Action/OUI, NAN, and NDI families.
- Identified existing monitor-mode lifecycle, monitor RX/TX ring setup, management TX/RX, vendor Action-frame/OUI, NAN discovery/data-path, NDI creation/deletion, and STA/NDI policy symbols.
- Distinguished these generic Qualcomm/NAN features from AWDL-specific behavior; symbol presence does not prove frame injection, monitor-vdev TX, channel scheduling, or concurrent STA/AWDL operation.
- Corrected the vermagic interpretation: module local-version suffix `-maybe-dirty` differs from the reported live kernel's git suffix; only the 6.6.139 Android 15 4k base matches textually. The previously recorded SHA-256 equality to the live module remains the binary identity proof.

### Files changed
- Updated `research/ZUXOS_LIVE_WLAN_IDENTITY.md`.
- Updated `research/KNOWN_EVIDENCE.md`.
- Updated `docs/PORTING_PLAN.md`.
- Updated this journal.

### Git record
- Repository: `vkey68vn/Y700-AWDL-ZUXOS`
- Branch: `port/awdl-android`
- Module report commit: `d57e90823886bd59b2f88a0d31d2c6cdca88d6b1`
- Known evidence commit: recorded in this work unit's following commit.
- Port plan commit: recorded in this work unit's following commit.
- Journal commit: this work unit's final commit.
- The binary remains uploaded on `main`; no changes were made to `main`.

### Checks actually performed
- Static ELF symbol-table inspection only; no binary execution.
- No Android build, no module load/unload, no radio mode/channel change, no firmware replacement, no flash, no partition write, and no iPhone AirDrop test.

### Findings / blockers / unknowns
- The stock driver already has extensive monitor, management-frame, Action/OUI, NAN, and NDI support surfaces.
- This can reduce the amount of low-level groundwork required, but exact AWDL TX/RX and coexistence patches still need source-level comparison and runtime proof.
- NAN/NDI is not AWDL.
- Exact qcacld/qca-wifi-host-cmn source revision, kernel build output/Module.symvers, and ABI parity remain unresolved.

### Next action
Diff the reference AWDL patches against the matching source revision if obtainable; otherwise map each patch hunk to the existing ELF symbol families and explicitly mark source-level unknowns. Obtain exact Y700 kernel Module.symvers/build metadata before considering any rebuilt module. Preserve stock module and radio state.


## 2026-12-25 — Y700 stock driver mapped against AWDL reference patches

### Objective
Determine which Qualcomm radio primitives already exist in the exact active Y700 WLAN binary and isolate the reference-specific integration that still requires source/ABI comparison.

### Work performed
- Re-read `AGENTS.md`, current progress journal, port plan, known evidence, live WLAN identity report and Android reference audit before editing.
- Re-fetched and reviewed the complete primary reference patches 0001 (qcacld-3.0; 1,885 lines) and 0002 (qca-wifi-host-cmn; 159 lines), plus its HANDOFF.
- Enumerated the patch footprint across HDD, WMA, P2P and NDI lifecycle; identified concurrent `awdlndi0` + `awdlmon0`, raw AWDL WMA TX bridge, WMI RX MAC filter/event path, and DP monitor RX descriptor/TLV/filter/ring coexistence changes.
- Compared these requirements against the already parsed exact Y700 ELF symbol table. Confirmed generic stock symbol families for monitor lifecycle/rings, management TX/RX, Action/OUI, NAN/NDI and STA/NDI policy.
- Classified symbol-level matches separately from unverified runtime behavior; did not claim that missing AWDL-specific names prove missing functionality.
- Created a file-by-file/capability mapping and updated the live module report, known evidence and port plan.
- Kept the user-uploaded binary on `main`; all new work was committed only to `port/awdl-android`.

### Files created/changed
- Added `research/Y700_REFERENCE_PATCH_MAPPING.md`.
- Updated `research/ZUXOS_LIVE_WLAN_IDENTITY.md`.
- Updated `research/KNOWN_EVIDENCE.md`.
- Updated `docs/PORTING_PLAN.md`.
- Updated this journal.

### Git record
- Repository: `vkey68vn/Y700-AWDL-ZUXOS`
- Branch: `port/awdl-android`
- Mapping report commit: `720a742a1343c8887274cbd6b2370de7bea3c708`
- Live module report commit: `9be58ccde2498ae5b1d6dbfc32be5a50bab97382`
- Known evidence commit: `8465cab13eb8a37f10431be8453bb11c32f32463`
- Port plan commit: `ff6651e6078e772366366b253460c584dc359be6`
- This journal update follows those commits.
- No change was made to `main`; the uploaded binary remains in its original user-upload commit.

### Checks actually performed
- Complete reference patch files and handoff fetched and reviewed.
- Patch file footprint and key function/API additions enumerated.
- Compared patch requirements to the previously parsed exact Y700 ELF symbol table and module metadata.
- Documentation changes committed on the development branch.
- No Android source build, module execution/load/unload, radio-mode/channel change, frame injection, firmware modification, flash, partition write, or native iPhone AirDrop test was performed.

### Findings / blockers / unknowns
- The stock module already contains a substantial set of generic Qualcomm monitor, management TX/RX, Action/OUI, NAN/NDI and concurrency primitives.
- The likely port work is concentrated in orchestration and cross-layer integration: concurrent NDI + monitor lifecycle, WMA raw AWDL TX, WMI RX MAC filter/event handling, and DP RX descriptor/filter/ring coexistence.
- Static ELF symbols cannot prove that these paths work with AWDL frame formats or STA coexistence.
- The 584 Y700 `__versions` entries cannot be reconciled with the reference's 1,209-entry ABI gate without exact Y700 source/build outputs and `Module.symvers`.
- Exact ZUXOS qcacld-3.0 / qca-wifi-host-cmn / fw-api source revision, generated config and kernel build metadata remain unavailable.
- Native iPhone AirDrop on Y700 remains untested.

### Next action
Locate the exact ZUXOS Android Qualcomm WLAN source package/revision and matching kernel build outputs (`Module.symvers`, generated config, toolchain and structure definitions). Then perform the source hunk and CRC/ABI comparison before any implementation or runtime radio test. Preserve the stock module and radio state; `main` remains untouched.


## 2026-12-25 — AWDL userspace build scaffold

### Objective
Start implementation on the userspace side without waiting for or modifying the Y700 WLAN kernel module.

### Work performed
- Re-read `AGENTS.md`, the architecture document, current porting plan, and progress journal before editing.
- Inspected the primary Android Qualcomm AirDrop reference README, handoff, build layout, and its userspace build script.
- Confirmed the reference separates the AWDL engine from kernel integration and uses `t4t5/omdrop-owl` with Android standalone patches.
- Added `scripts/build_awdl_userspace.sh` on the development branch. It targets static arm64 musl binaries, fetches the four Android/musl userspace patches from pinned reference commit `a2a898905e11b5d811f03465188704fbf7c881a6`, checks each patch before applying it, and generates SHA-256 sums for build outputs.
- Required an explicit immutable `OMDROP_OWL_REF` so builds cannot silently track an unpinned upstream branch.

### Files created/changed
- Added `scripts/build_awdl_userspace.sh`.
- Updated `docs/PORTING_PLAN.md`.
- Updated this journal.

### Git record
- Repository: `vkey68vn/Y700-AWDL-ZUXOS`
- Branch: `port/awdl-android`
- Build scaffold commit: `e3baaba05f7b97b5f48acbf60ae63fed2d79569a`
- Documentation commits: recorded in the subsequent commits for this work unit.

### Checks actually performed
- Reviewed the reference build script and verified the patch filenames and target build package names against its repository layout.
- Reviewed the new script text for explicit source pinning, patch preflight, arm64 target, and SHA-256 output.
- Ran `bash -n scripts/build_awdl_userspace.sh` in an isolated shell check: PASS. The script itself was not executed; no Rust build, network patch-application test, APK build, kernel build, or device test is claimed.
- No Y700 module/radio state was changed, and no firmware, partition, or boot image was modified.

### Findings / blockers / next action
- Userspace implementation can proceed independently of rebuilding the Qualcomm driver.
- The exact `omdrop-owl` source commit still needs to be selected and pinned; therefore the build scaffold is not yet reproducible end-to-end.
- Next: pin and validate the userspace source revision, execute the arm64 build, then begin Android service/APK integration. Driver patching remains gated on matching Qualcomm source/build inputs. Native iPhone AirDrop on Y700 remains unverified.


## 2026-12-25 — Correct and pin OWL Rust source repository

### Objective
Resolve the upstream repository move and pin the actual Rust AWDL engine source required by the Android build scaffold.

### Work performed
- Found that the old `t4t5/omdrop-owl` GitHub URL redirects to a distinct Omdrop package repository; it is not the Rust workspace expected by the reference build script.
- Located the active Rust workspace at `t4t5/owly`.
- Pinned reviewed source commit `b611c3024924cf9fa20a048dfeaaafd3ce1e39c2`.
- Verified that the preimage blob hashes for `crates/owly-awdl/src/frame.rs` and `crates/owly-awdl/src/node.rs` exactly match the index hashes in the Android standalone patch. This confirms the important AWDL frame/node patch is based on this exact source tree.
- Corrected `scripts/build_awdl_userspace.sh` to clone `t4t5/owly` and use the immutable pin by default. The Qualcomm reference patches remain fetched from immutable reference commit `a2a898905e11b5d811f03465188704fbf7c881a6`.

### Files changed
- Updated `scripts/build_awdl_userspace.sh`.
- Updated `docs/PORTING_PLAN.md`.
- Updated this journal.

### Git record
- Repository: `vkey68vn/Y700-AWDL-ZUXOS`
- Branch: `port/awdl-android`
- Source-pin script correction: `3fdfb569d6ca2db7a6a15acda8c86e5d8f75ec3e`
- Plan and journal updates are committed after this work unit.

### Checks actually performed
- Confirmed upstream commit exists and inspected its Cargo workspace repository tree.
- Confirmed exact Git blob hashes for the AWDL frame and node source files match the Android standalone patch preimage hashes.
- No patch was applied to a local checkout; no Rust compile, APK build, kernel build, module load, radio test, flash, or partition write is claimed.

### Findings / blockers / next action
- The Rust source pin and core AWDL patch base are now aligned, removing the prior ambiguous repository URL.
- Next: run the build script in a Linux environment, capture patch-application results for all four patches, then resolve compile errors for Android/musl. After a reproducible userspace build, integrate the binaries into the Android service/APK.
- Y700 Qualcomm driver integration remains a separate task; native iPhone AirDrop on Y700 remains unverified.


## 2026-12-25 — Add reproducible CI build path

### Objective
Make the pinned userspace build executable in a clean Linux environment and retain output artifacts for subsequent Android integration.

### Work performed
- Added GitHub Actions workflow `.github/workflows/build-awdl-userspace.yml`.
- The workflow provisions Clang/LLVM/LLD on Ubuntu 24.04, invokes the pinned arm64-musl build script with the exact OWL source commit, and uploads binaries plus SHA-256 manifest as a short-lived artifact.
- Workflow triggers on manual dispatch and relevant development-branch changes.

### Files created/changed
- Added `.github/workflows/build-awdl-userspace.yml`.
- Updated this journal and the porting plan.

### Git record
- Repository: `vkey68vn/Y700-AWDL-ZUXOS`
- Branch: `port/awdl-android`
- CI workflow commit: `5a3aeb583a231db1b838129e4a2e6f8f87c49726`
- Plan and journal commits follow this entry.

### Checks actually performed
- Reviewed workflow YAML structure and verified its paths, pinned source SHA, build command, and artifact paths against the current script.
- No workflow run has been started or observed yet. No build success is claimed.
- No APK, kernel module, device state, radio, firmware, or partition was modified.

### Findings / blockers / next action
- A clean CI build route now exists; the next meaningful result is the Actions run and any patch/compiler errors it reports.
- After the first successful arm64 build, proceed with Android service/APK integration and a narrow radio backend interface.
- Y700 driver patching remains separate and must not replace the stock module. Native iPhone AirDrop on Y700 remains unverified.


## 2026-12-25 — First CI attempt and local shell syntax check

### Results
- GitHub Actions run `51745260790` was created for workflow `Build AWDL userspace (arm64)` and ended with conclusion `failure`.
- The associated job `159965319413` had runner ID `0` and an empty steps array, failing before checkout/setup/build steps. The job-log endpoint returned no retained log payload. This does not establish a source, patch, or compiler failure.
- Independently ran `bash -n` against the exact committed build-script text in a temporary local file: PASS.
- No Rust compilation, patch application, APK build, kernel build, or device test has completed.

### Next action
Resolve why this repository's GitHub Actions job is not being assigned a runner (the run has no steps/logs), then rerun the workflow. Do not treat the current failure as a code-build result.


## 2026-12-25 — Diagnose and correct OWL patch base mismatch

### Objective
Resolve the first real CI patch-application failure without dropping Android standalone support or blindly changing patch contents.

### Work performed
- Re-read AGENTS.md, the current porting plan, progress journal, build script, workflow and reference patch mapping before editing.
- Retrieved the complete pinned reference patches 0003–0006 and inspected the failed 0004 hunks.
- Queried OWL's per-file commit history and compared Git blob SHA values against every patch preimage. Found the reference series was assembled against a compatible historical source snapshot, not the later b611c302... commit used by the first run.
- Identified OWL commit 658980a647696bdc45ac92e106f83fd9234517fe as the source snapshot whose blobs match the patch preimages for all touched files: airdrop.rs, main.rs, staging.rs, mdns.rs, proto/mdns.rs, receiver.rs, sender.rs, frame.rs, and node.rs.
- Updated the build script to use canonical repository URL https://github.com/t4t5/owly.git and default to that immutable patch-compatible source SHA.
- Updated the workflow's explicit source SHA to the same commit.
- Documented the source-base correction in the porting plan.

### Files changed
- scripts/build_awdl_userspace.sh
- .github/workflows/build-awdl-userspace.yml
- docs/PORTING_PLAN.md
- This journal.

### Git record
- Repository: vkey68vn/Y700-AWDL-ZUXOS
- Branch: port/awdl-android; main untouched.
- Script commit: 737087fba944478b06324e6a99bf2b7839b173ea
- Workflow commit: 1e899a23d1eee133878c4fc1b0ce08536c6a761d
- Plan and journal commits follow this entry.
- OWL source pin: 658980a647696bdc45ac92e106f83fd9234517fe.

### Checks actually performed
- Compared full Git blob SHA values from OWL history with the abbreviated preimage hashes recorded in reference patch 0004 and the other patch files.
- Confirmed all nine relevant patch target files match their expected preimage blobs at the selected OWL commit.
- Confirmed the script and workflow both carry the same immutable source pin.
- The previous CI run proved runner assignment, checkout and tool installation now work, but patch 0004 failed against the later source snapshot.
- No successful git apply --check on the new source pin, Rust build, APK build, kernel build, device radio change or iPhone test has yet been run.

### Findings / blockers / next action
- Root cause of the patch failure is now isolated to using an OWL source revision newer than the patch series' expected file states; no patch hunk has been discarded or weakened.
- Next: allow the push-triggered Actions run to execute against the corrected source pin. If all four patches apply, continue to the first ARM64 musl compile and fix any genuine compile errors. Do not claim a binary exists until the artifact upload succeeds.


## 2026-12-25 — First successful AWDL userspace ARM64 build

### Objective
Run the corrected pinned OWL source and reference patch series through GitHub Actions and retain reproducible build outputs.

### Work performed
- Observed workflow run 51746149036 on branch port/awdl-android, commit 61a2c1c8ef7e15e46af32810a25ed2e0d928313c.
- Confirmed GitHub runner setup, checkout and Clang/LLVM/LLD installation succeeded.
- Confirmed the four reference patches applied successfully against OWL source commit 658980a647696bdc45ac92e106f83fd9234517fe.
- Confirmed Rust release compilation completed for target aarch64-unknown-linux-musl. The three executable outputs were owly, owlyd and omdrop-owl.
- Confirmed Actions artifact upload succeeded, including SHA256SUMS.

### Files changed
- docs/PORTING_PLAN.md
- This journal.
- No binary was committed to the repository; build outputs remain in the Actions artifact.

### Git record
- Repository: vkey68vn/Y700-AWDL-ZUXOS
- Branch: port/awdl-android; main untouched.
- Successful build source commit: 61a2c1c8ef7e15e46af32810a25ed2e0d928313c.
- Plan update commit follows this entry; journal update commit follows the plan.
- OWL source: 658980a647696bdc45ac92e106f83fd9234517fe.
- Reference patch source: a2a898905e11b5d811f03465188704fbf7c881a6.

### Checks actually performed
- GitHub Actions run conclusion: success.
- Build step: success; Rust release build finished in 1m 15s.
- Artifact upload step: success; 4 files uploaded.
- Artifact name: awdl-userspace-aarch64-musl.
- Artifact ID: 17832941397; size: 10,016,987 bytes; artifact ZIP SHA-256: 1aee2aa0d930407639787e9770fab68da8836078ec6d20dfd11188c0eb692dd9.
- Artifact URL: https://github.com/vkey68vn/Y700-AWDL-ZUXOS/actions/runs/51746149036/artifacts/17832941397.
- One non-fatal compiler warning remains: AIRDROP_PORT is unused after the multi-port standalone patch. The build still completed successfully.
- No Android APK, on-device execution, radio-driver patch/build, frame injection, or native iPhone AirDrop test was performed.

### Findings / blockers / next action
- The pinned userspace source and all four patches now compile successfully into static ARM64 musl binaries.
- This does not establish Android runtime compatibility, because the artifact targets aarch64-unknown-linux-musl rather than Android NDK/bionic; runtime test and packaging decision are still required.
- Next: inspect the artifact's binary metadata/checksum manifest, then design the Android service/APK wrapper and test binaries in a safe, reversible way. The Qualcomm radio backend still requires exact ZUXOS source/ABI reconciliation; no module replacement or radio mutation is authorized.


### Artifact integrity inspection — 2026-12-25
- Downloaded Actions artifact 17832941397 into the working environment and inspected the ZIP contents.
- Confirmed it contains exactly four files: SHA256SUMS, owly-aarch64-musl, owlyd-aarch64-musl and omdrop-owl-aarch64-musl.
- `file` identifies all three executables as ELF 64-bit LSB ARM aarch64, statically linked.
- Recomputed each executable SHA-256 and confirmed exact matches with the bundled SHA256SUMS:
  - omdrop-owl-aarch64-musl: f7e678b2d64a10e76642c26b2d04246c26879393ea82e9c53052627ab3148845
  - owly-aarch64-musl: 3e2449e1b502f27bbcb9b5c3391bc690a731c03418b13608b9fe89157e9aa5f5
  - owlyd-aarch64-musl: 116e369909bee66439c60a7014158cd9bfabdb7b8deacaf5ef50e4191b9767de
- No execution test was performed on Android. Static Linux-musl ELF metadata does not prove Android compatibility.


## 2026-12-25 — Prepare safe Android binary execution smoke test

### Objective
Establish whether the built static ARM64 musl tools can start on the actual Android 17 / TB322FC runtime before packaging or attempting radio operations.

### Work performed
- Added scripts/smoke_test_android_userspace.sh. It checks aarch64, validates the three executable hashes against SHA256SUMS, then invokes only owly --help, owly standalone --help and owlyd --help.
- Added docs/ANDROID_USERSPACE_SMOKE_TEST.md with artifact extraction and ADB/KernelSU invocation instructions.
- Explicitly excluded starting owlyd or the standalone AWDL engine, creating TAP/monitor interfaces, changing routes/channels, loading modules, or transmitting frames.
- Ran POSIX shell syntax validation with sh -n against the exact script content: PASS.

### Files changed
- scripts/smoke_test_android_userspace.sh
- docs/ANDROID_USERSPACE_SMOKE_TEST.md
- docs/PORTING_PLAN.md
- This journal.

### Git record
- Repository: vkey68vn/Y700-AWDL-ZUXOS
- Branch: port/awdl-android; main untouched.
- Smoke-test script commit: 750a237935a9aca82cf36255295ba3858a1f80c6.
- Test guide commit: 9a0f59070d6277bfc750e1ce2503ecf6f3a10a3e.
- Plan and journal commits follow this entry.

### Checks actually performed
- POSIX shell syntax check (sh -n): PASS.
- No execution on the physical Y700 has been performed; this is only a prepared smoke test.
- No APK was built. No radio interface, route, channel, driver, firmware, kernel, partition or device state was changed.

### Findings / blockers / next action
- The userspace artifact is integrity-checked and the device-side execution test is now narrowly scoped and safe.
- Next: run the documented smoke test once on TB322FC. If CLI startup passes, proceed to Android service/APK packaging design; actual radio start remains blocked on exact ZUXOS qcacld/qca-wifi-host-cmn source and ABI reconciliation.
