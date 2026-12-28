# Build status

## Repository work

- Target branch: `taoyao-gsi`; the original `common` branch is untouched.
- Target: Xiaomi 12 Lite (`taoyao`), Qualcomm SM7325/Yupik, ARM64, Adreno 642L.
- Initial graphics target: software rendering (`GSI_GPU=none`).
- The upstream source archive was downloaded and inspected successfully by GitHub Actions run [52220401808](https://github.com/Dx23456/hakios-xnu-kernel/actions/runs/52220401808).
- The audit confirms a generic Qualcomm `sm7325.json` profile and a Xiaomi POCO X5 Pro (`redwood`) product profile.
- The archive's Xiaomi board profile is specifically `redwood`; the audit found no `taoyao` product/board profile.
- Cross-checking the public [taoyao Android device tree](https://github.com/taoyao-aosp/android_device_xiaomi_taoyao) confirms taoyao-specific facts: `TARGET_BOOTLOADER_BOARD_NAME := taoyao`, `TARGET_BOARD_PLATFORM := lahaina`, ARM64/armv8-2a, boot header v3, 4096-byte kernel pages, separate DTBO, A/B partitions, metadata partition, and Android shipping API level 31. Its `BoardConfig.mk` is an Android build configuration, not a Darwin board DTS; it does not close the upstream HakiOS board-porting gap.
- Upstream README says a new phone requires its own `board.dts` and `soc.dtsi`, and identifies the POCO X5 Pro device/UEFI repositories as separate inputs. Therefore the redwood product profile is not proof that taoyao is supported.
- The original `common` branch remains untouched.

## What the source audit established

The upstream SM7325 defaults list Snapdragon 778G/780G and Adreno 642L, which match the taoyao SoC/GPU family. The redwood profile also uses SM7325/Yupik and a 1080x2400 display. However, its boot metadata, framebuffer base, touchscreen, display, UFS and board-specific settings must not be copied blindly to taoyao.

**Current engineering blocker:** obtain/derive and validate taoyao-specific device-tree and board data (DTS/DTB, panel/display pipeline, touch controller, UFS, regulators, GPIOs, interrupt map, boot image layout and partition/DSU facts). Until that exists, a redwood-derived profile would be speculative and is not safe to call a taoyao port.

## Published GSI release verification

The upstream release-verification workflow attempted to download `HackiOS-GSI-iOS27.2-arm64.img.xz`, but Google Drive returned its download-quota error ("Too many users have viewed or downloaded this file recently"). This is a hosting restriction, not a checksum mismatch. The release has not been independently verified by this repository.

Published SHA-256 advertised upstream:

```
1e0526052f11eb77bb7e532b631625b4518a0ae8a1a997cbc290d659fa3ee5b5
```

A checksum pass would prove file integrity only, not taoyao hardware compatibility. Follow the upstream DSU instructions; do not fastboot-flash the GSI.

## Custom build pipeline

The existing `.github/workflows/taoyao-gsi.yml` remains a draft, not a validated build. It currently asks for external `system.img` and `kernel.gsi` inputs, and its toolchain/SDK/APFS setup has not passed upstream preflight. In particular, the GSI layer builder expects a ready `GSI_KERNEL=kernel.gsi`; Ubuntu LLVM alone is not a substitute for the upstream XNU cross-toolchain and host tools.

Before calling the image built, the pipeline must provision matching upstream kernel/toolchain inputs, pass `gsi/build.sh check`, build all layers, and pass `gsi/build.sh verify`.

## Device safety gates

Before any phone test, confirm the current taoyao vendor Android version/API, kernel version, ARM64 support, dynamic partitions, /metadata, free space and DSU support. Test through DSU only, never by flashing the GSI to boot/system/vendor/vbmeta/super. Keep a stock recovery path available. A successful CI image build still does not certify Wi-Fi, audio, touch, sensors, Bluetooth, camera, GPU, calls or modem support.

## Current result

- Upstream source archive download and SM7325/redwood configuration audit: **passed**.
- taoyao-specific board/device-tree support: **not present in inspected source; blocked**.
- Published prebuilt GSI download: **blocked by Google Drive quota**.
- Custom taoyao GSI build: **not passed**.
- Phone boot test: **not performed**.
