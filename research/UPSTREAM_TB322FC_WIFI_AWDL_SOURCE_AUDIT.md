# Upstream TB322FC Wi-Fi / AWDL source audit — 2026-12-25

## Source inspected
Repository: https://github.com/chenyuhao0628/legion-y700-gen4-macos
Branch: `main`
Commit/tree inspected: `4cd76d7f7f50146ddaf317ee4fb829fd38d91809`
Primary files:
- `boards/elden/board.toml`
- `boards/elden/elden.dts`
- `config/elden_config.toml`
- `patches/v0.15.0-elden/01-board-and-pins.patch`
- `patches/v0.15.0-elden/06-wifi-bt-usb-dp-gpu.patch`
- `config/experiments.jsonl`
- `README.en.md`
- `docs/PERFORMANCE_OPTIMIZATION_SPEC.md`

## Hardware identity evidence
- The source explicitly identifies TB322FC / elden / SM8750P.
- The board configuration and Wi-Fi profile descriptions identify the wireless chipset as **Qualcomm WCN7851 Wi-Fi 6**.
- The same source identifies **WCN7861 Bluetooth 6**; do not conflate the Bluetooth companion with the Wi-Fi chipset.
- The board configuration and performance notes associate WCN7851 with PCIe0 / PCIe0 PHY. This is consistent with the source's Wi-Fi driver architecture.
- The macOS project pins Wi-Fi firmware assets by filename, size, and SHA-256 in `config/elden_config.toml`: `amss20.bin`, `phy_ucode20.elf`, `aux_ucode20.elf`, `bdwlan` data, and regulatory/QDSS assets. The actual proprietary firmware payloads are not included in the repository; the project extracts them from the user's own device/firmware source.
- The Android report's `wcn7750`, `qca6750`, `peach` and other directory names were therefore not a reliable way to identify the active chip. The upstream board-specific evidence is much stronger and points to WCN7851.

## Driver implementation evidence
The upstream patch series adds/adjusts a board-specific `drivers/soc/wifi/Sm8750Wifi` implementation, including:
- WMI association and VDEV setup tailored to the TB322FC OEM firmware.
- HTT SRNG setup length adjustment to 56 bytes for the elden `amss20.bin` firmware.
- WCN7861/WCN7851-family datapath ring handling and the elden-specific idle-link cookie format.
- WBM/TX completion and RX datapath handling.
- Adaptive polling with a dedicated AWDL fast-wake tier (500 microseconds), plus 250 microseconds for blocked TX and 1/2/6 ms idle tiers.
- Power-save sequencing that disables station power save while the AWDL bridge is active.
These are macOS/UniXNU driver changes, not Android kernel patches. Their register, DMA, SMMU, WMI, and firmware assumptions must not be transplanted into Android without mapping the Android Qualcomm vendor stack.

## AWDL evidence in upstream project
The experiment ledger records:
- Experiment #29: `awdl0` active on the Mac host during a Wi-Fi stability run. This is evidence of AWDL interface bring-up, not iPhone AirDrop.
- Experiment #49: WCN7851 association on 5 GHz channel 52 and the upstream project's AWDL path reported healthy.
- Experiment #58: bidirectional native AirDrop with a **host Mac**, using `awdl0` channel 149/6 in Everyone mode.
- Later experiment #62 records `awdl0` UP during Apple-services checks.
The README's Wi-Fi 6 support claim and experiment records show this hardware/source stack has working Wi-Fi and AWDL on the upstream macOS environment. The explicitly recorded AirDrop peer is a Mac host. This does not establish iPhone-to-Android interoperability or an Android AWDL port.

## Capability/evidence matrix

| Question | Source-tree finding | Status for Android ZUXOS |
|---|---|---|
| Exact Wi-Fi chipset | WCN7851 | Strong board-specific source evidence; not yet cross-checked against active Android driver binding |
| Bluetooth companion | WCN7861 | Strong source evidence; BLE/AWDL discovery integration still unverified on Android |
| Wi-Fi firmware family | `amss20.bin`, `phy_ucode20.elf`, `aux_ucode20.elf`, board data | Names/hashes pinned; Android active firmware path/version still unknown |
| Wi-Fi 6 association/data path | Implemented and reported working in upstream macOS | Does not prove Android driver's API capabilities |
| AWDL on this hardware | Upstream macOS AWDL bridge and host-Mac AirDrop reported working | Protocol/radio path is plausible on hardware; Android implementation unproven |
| Monitor mode / arbitrary injection | Not established by the source excerpts reviewed | Unknown for Android; do not infer from AWDL success in macOS |
| Channel scheduling / AP concurrency | AWDL host-Mac operation reported; internal macOS driver handles its own radio policy | Android vendor stack behavior remains unknown |
| iPhone peer interoperability | No iPhone peer result identified in the inspected evidence | Not proven |

## Revised engineering decision
1. Stop treating exact chipset identity as an open-ended question: use **WCN7851** as the board-source baseline for TB322FC.
2. Keep the on-device report as a limited Android runtime snapshot; its permission denials do not invalidate the upstream hardware identification.
3. The remaining device-side question is not "what chip is this?" but "which Android WLAN driver/firmware build is active, and what frame/channel interfaces does it expose?"
4. Inspect Android vendor source/configuration and the actual ZUXOS firmware image first. Use a narrowly scoped KernelSU read-only probe only if the source/firmware package cannot answer active binding or loaded firmware identity.
5. Reuse the upstream project as hardware/protocol behavior evidence, not as code that can be copied directly into an Android APK. Its Wi-Fi driver is a kernel-level macOS implementation. An APK cannot itself replace the radio driver's low-level frame scheduler.
6. Do not claim native iPhone AirDrop support until a real iPhone sees the Y700 in the native picker and bidirectional file transfers pass SHA-256 verification.

## Limits of this audit
- Source-tree inspection is not a live inspection of the user's installed ZUXOS vendor image.
- The macOS project's proprietary firmware payloads are not committed to the repository.
- The inspected experiment results are claims recorded by the upstream project; they are not independently reproduced by this Android port.
- No code was copied, no device state was changed, and no Android build or iPhone test was performed during this audit.


## Android chipset-label cross-check added — 2026-12-25

A later audit of Android AWDL implementations found a naming discrepancy that must be preserved rather than papered over:
- `Th0rgal/qualcomm-airdrop` describes an SM8750 / `peach_v2` device as WCN7851 and reports native AirDrop with real iPhones.
- Other Android `peach_v2` references and OPAirDrop documentation identify the same driver family as WCN7861, while distinguishing `17cb:110e` (peach) from `17cb:1107` (kiwi / WCN785x family).
- A separate OnePlus/SM8750 tooling repository also labels `peach_v2` as WCN7851, but reports a monitor TX path that did not radiate on its tested firmware.

This does not invalidate the board-source observations above, but it means the marketing part number is not yet independently settled for the Y700 unit. For Android porting, treat **SM8750 + actual WLAN PCI ID + `qca_cld3_peach_v2`/modalias + firmware identity** as the reliable matching tuple. The board tree's WCN7851 label remains a board-source finding, not a substitute for live Android identification.
