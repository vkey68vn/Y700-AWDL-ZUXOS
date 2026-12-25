# Y700 stock WLAN vs Android AWDL reference — patch mapping

Date: 2026-12-25  
Target: Lenovo TB322FC / ZUXOS 2.5.10.031 / Android 17 / kernel 6.6.139  
Stock artifact: `qca_cld3_peach_v2.ko`, uploaded by the user to `main` in commit `cdbff47093d6845ccf9d22614ebbd1e4e94554de`. The independently calculated SHA-256 equals the live module hash in the user's read-only device report.

## Purpose and evidence rules

This document maps the primary Android reference patch series to the exact stock Y700 module's static ELF evidence. It is a planning map, not a source diff: the ZUXOS qcacld-3.0 and qca-wifi-host-cmn source trees and matching build outputs have not been obtained.

Evidence labels:
- **Present in binary:** relevant symbol family exists in the uploaded stock ELF.
- **Reference adds glue/policy:** the reference patch implements orchestration or a specific path around existing Qualcomm facilities.
- **Unverified:** symbol presence does not establish runtime behavior or patch absence.
- **Source/ABI blocker:** cannot safely implement/rebuild until matching source and build metadata are found.

## Reference patch footprint

Primary source: https://github.com/Th0rgal/qualcomm-airdrop

### Patch 0001 — qcacld-3.0

Files touched:
- `components/target_if/p2p/src/target_if_p2p.c`
- `core/hdd/inc/wlan_awdl_api.h` (new)
- `core/hdd/src/wlan_hdd_awdl.h` (new)
- `core/hdd/src/wlan_hdd_main.c`
- `core/hdd/src/wlan_hdd_nan_datapath.c`
- `core/wma/src/wma_awdl_bridge.h` (new)
- `core/wma/src/wma_data.c`
- `core/wma/src/wma_dev_if.c`

Key reference additions:
1. HDD controller creates a concurrent NDI vdev (`awdlndi0`) and radiotap monitor netdev (`awdlmon0`) while preserving the normal STA interface.
2. NDI and monitor lifecycle are coordinated through `osif_vdev_sync`; teardown unregisters and waits for operations before destroying adapters.
3. Monitor netdev TX is redirected to a WMA bridge instead of relying on the ordinary monitor netdev path.
4. WMA bridge transmits AWDL Vendor Action and unassociated QoS Data traffic through Qualcomm firmware/WMI mechanisms.
5. A WMI RX MAC filter is armed on the NDI vdev for hardware ACK reception; the P2P event path is extended to consume its asynchronous reply.
6. Monitor channel/MAC changes and driver exit update or clean up the NDI, bridge, filters, and monitor state.
7. Module parameters expose enable/frequency/MAC and runtime status controls; these are reference implementation details, not an instruction to copy defaults blindly.

### Patch 0002 — qca-wifi-host-cmn

Files touched:
- `dp/wifi3.0/monitor/1.0/dp_rx_mon_dest_1.0.c`
- `dp/wifi3.0/monitor/dp_mon_filter.c`

Key reference additions:
1. Safely skip monitor descriptor paths when a raw 802.11 header is unavailable.
2. Add an AWDL-specific monitor RX filter for Action management frames and unassociated QoS Data.
3. Preserve/override RX TLV offsets and descriptor layout for the relevant monitor LMAC while retaining the normal STA RXDMA path.
4. Coordinate monitor RX filter selection with the HDD AWDL coexistence ownership flags and monitor LMAC.

## Mapping to the exact Y700 stock ELF

| Required capability / reference change | Y700 binary evidence | Assessment |
|---|---|---|
| Monitor mode lifecycle | `wlan_hdd_cfg80211_set_monitor_mode`, `hdd_open_adapters_for_monitor_mode`, `hdd_monitor_mode_vdev_status`, `dp_vdev_set_monitor_mode`, `dp_reset_monitor_mode` | **Present in binary.** Does not prove the reference's concurrent AWDL monitor lifecycle or TX semantics. |
| Monitor RX/TX rings | `dp_vdev_set_monitor_mode_buf_rings`, `dp_vdev_set_monitor_mode_rings`, `dp_vdev_set_monitor_mode_buf_rings_rx_2_0`, `dp_vdev_set_monitor_mode_buf_rings_tx_2_0` | **Present in binary.** Exact ring/filter/descriptor behavior still requires matching source and runtime evidence. |
| Management TX/RX | `nbuf_tx_mgmt`, `wma_mgmt_unified_cmd_send`, `send_mgmt_cmd_tlv`, `wma_mgmt_tx_completion_handler`, `wma_mgmt_rx_process`, `tgt_mgmt_txrx_rx_frame_handler`, `cfg80211_rx_mgmt_ext`, `cfg80211_mgmt_tx_status_ext` | **Present in binary.** Not proof that arbitrary Apple-OUI AWDL frames pass host/firmware policy. |
| Vendor Action/OUI handling | `drv_cmd_send_action_frame`, `hdd_sendactionframe`, `action_oui_send`, `tgt_action_oui_send`, `ucfg_action_oui_send` | **Present in binary.** Not proof that the reference raw AWDL frame format or unassociated TX path is supported. |
| NAN / NDI creation and deletion | `wlan_hdd_cfg80211_start_nan`, `target_if_nan_datapath_req`, `os_if_nan_process_ndi_create`, `hdd_close_ndi`, `wma_add_sta_ndi_mode`, `wma_delete_sta_req_ndi_mode` | **Present in binary.** The reference's concurrent NDI + monitor orchestration, frequency policy and cleanup glue remain unverified. NAN is not AWDL. |
| NDI/STA concurrency policy | NDI/STA policy helper symbols exist in the stock ELF | **Partially present.** Need source-level comparison of allowed vdev combinations and policy decisions. |
| WMA raw AWDL TX bridge | Generic WMA management TX symbols exist; no verified AWDL bridge implementation identified | **Unverified / likely port-specific glue.** Must inspect source before calling it absent. |
| WMI hardware RX MAC filter | Reference calls `WMI_VDEV_ADD_MAC_ADDR_TO_RX_FILTER_CMDID`; stock ELF includes generic WMI/management plumbing, but no proven equivalent bridge behavior | **Unverified.** Need source and event-path comparison. |
| P2P asynchronous filter reply handling | Generic P2P and WMI event plumbing exists; no exact AWDL reply path proven | **Unverified.** |
| RX descriptor/TLV coexistence | Monitor RX datapath symbols exist; reference patch changes `dp_rx_mon_dest_1.0.c` and `dp_mon_filter.c` | **Unverified.** Exact offsets, LMAC routing and STA preservation are source/firmware-specific. |
| Netdevice lifecycle and synchronization | Generic HDD adapter/vdev lifecycle symbols exist | **Unverified.** Reference's `osif_vdev_sync`, unregister/wait/cleanup ordering must be reconciled with the exact source revision. |
| Channel scheduling / STA coexistence | No static ELF symbol can prove this behavior | **Runtime and source blocker.** Do not apply the reference's channel-6 default as a Y700 assumption. |

## Compatibility facts

- The uploaded binary is 20,170,464 bytes, ELF64 little-endian AArch64 ET_REL.
- Module name: `qca_cld3_peach_v2`.
- `.modinfo` vermagic: `6.6.139-android15-8-maybe-dirty-4k SMP preempt mod_unload modversions aarch64`.
- Running kernel reported by the device: `6.6.139-android15-8-g5d4cdf2ffe45-ab16023396-4k`. The local-version suffixes differ; do not describe the vermagic strings as identical.
- The binary contains 584 `__versions` entries. The reference handoff enforces 1,209 module-version CRCs plus structure-size checks. Different counts do not alone prove incompatibility, because source/config/export sets may differ; exact comparison requires matching source/build outputs.
- ELF debug/source paths identify Qualcomm `vendor/qcom/opensource/wlan/qcacld-3.0`, but no exact source tag/commit, `srcversion`, `QWLAN_VERSIONSTR`, Y700 `Module.symvers`, or complete vendor build config has been established.
- Reference handoff reports stock WLAN version 5.2.1.114E and kernel 6.6.46 on a Motorola Razr 60 Ultra. Those values must not be assigned to Y700.

## Engineering conclusion

The stock Y700 module already contains substantial generic radio primitives: monitor lifecycle/rings, management TX/RX, Action/OUI helpers, NAN/NDI datapath and some concurrency policy. This narrows the expected port to cross-layer glue and chipset/firmware-specific RX/TX/coexistence behavior.

It is **not yet safe to write or build a replacement module**. The missing source base and build outputs prevent a correct source diff, ABI comparison, and reliable patch application. Do not copy the reference `.ko`, unload/reload the active module, change monitor mode/channel, or inject frames as part of this static audit.

## Next actions

1. Locate a matching ZUXOS Android vendor source package or exact qcacld-3.0 / qca-wifi-host-cmn / fw-api source revision.
2. Obtain matching kernel build outputs, especially `Module.symvers`, generated config, compiler/toolchain metadata, and relevant structure definitions.
3. Compare all 584 Y700 module CRC entries against the exact target build exports and reconcile the reference's ABI/structure assertions.
4. Diff the reference patch against that exact source base, then classify each hunk as already present, required glue, conflicting implementation, or firmware-dependent.
5. Only after source/ABI reconciliation, design a removable RAM-test build and rollback plan. No device mutation is authorized by this document.

## Validation performed

- Read the two complete reference patch files and handoff.
- Enumerated patch file footprint and extracted the NDI/monitor lifecycle, WMA TX bridge, WMI RX MAC filter, and DP RX filter/ring changes.
- Compared the reference feature families with the previously parsed Y700 ELF symbol table and module metadata.
- No Android source was built, no module was executed or loaded, no device radio state changed, and no native iPhone AirDrop test was performed.
