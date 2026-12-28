# Xiaomi 12 Lite (taoyao) board-source audit

Date: 2026-12-28

## Source examined

- Kernel repository: https://github.com/skglab-dev/kernel_xiaomi_taoyao
- Android device tree: https://github.com/taoyao-aosp/android_device_xiaomi_taoyao
- HakiOS upstream GSI branch: https://github.com/oosexgang/hakios-xnu-kernel/tree/gsi

## Confirmed taoyao board identity

The kernel's `arch/arm64/boot/dts/vendor/qcom/taoyao-sm7325-overlay.dts` identifies the board as:

```dts
model = "taoyao based Qualcomm Technologies, Inc. Yupik IDP + PM7250B";
compatible = "qcom,yupik-idp", "qcom,yupik", "qcom,idp";
qcom,msm-id = <475 0x10000>, <515 0x10000>;
qcom,board-id = <0x1000B 0>;
xiaomi,board-id = <0xD 0>;
```

The overlay includes `taoyao-sm7325-pm7250b.dtsi`, which includes:
- `xiaomi-sm7325-pm7250b-common.dtsi`
- `camera/taoyao-sm7325-camera-sensor.dtsi`
- `taoyao-pinctrl.dtsi`
- `taoyao-audio-overlay.dtsi`

The Xiaomi common DTSI identifies the Yupik PMIC/display base and configures board-specific touch, fingerprint, audio, haptics, regulators, UFS and GPIO resources. These are Android/Linux DT bindings and are **not** directly interchangeable with a HakiOS full-phone UEFI/Darwin board description. However, the generic Android DSU GSI runs XNU as a Linux userspace process and uses the phone's existing kernel and Android HALs; a taoyao-specific Darwin board DTS is therefore not a prerequisite to building that generic GSI.

## Relevant Android build facts

The public Android device tree's `BoardConfig.mk` sets:
- `TARGET_BOOTLOADER_BOARD_NAME := taoyao`
- `TARGET_BOARD_PLATFORM := lahaina`
- `TARGET_ARCH := arm64`, `TARGET_ARCH_VARIANT := armv8-2a-dotprod`
- Boot header version 3, 4096-byte kernel pages, DTBO separated
- A/B OTA partitions and metadata partition

These facts confirm the platform family but do not establish that the HakiOS GSI can initialize every required Android HAL or device interface.

## HakiOS architecture and current build blockers

Upstream `doc/gsi/gsi.md` and `gsi/layers/kernel.sh` establish:
- This GSI does not replace the phone's boot image or Linux kernel.
- Layer 1 requires a prebuilt `kernel.gsi` supplied via `GSI_KERNEL=FILE`; this repository's GSI branch does not build that kernel.
- Layer 0 requires a matching/newer unpacked Google `aosp_arm64` `system.img`.
- Layer 2 requires Android NDK, SDK platform/build-tools and JDK.
- Layer 4 requires an unpacked iOS IPSW, `ldid`, `mkapfs`, and the XNU cross-compiler produced by the kernel build.
- Layer 5 requires e2fsprogs, AOSP `avbtool`, OpenSSL and other host tools.
- Upstream documentation says an image was assembled and verified on a Mac, but explicitly says no image of this tree had been booted on a phone yet.

The upstream image build is therefore not a simple GSI repack. The current custom workflow cannot be considered complete until all layers pass upstream `gsi/build.sh check`, `gsi/build.sh all`, and `gsi/build.sh verify`.

## Next engineering actions

1. Obtain the matching upstream kernel/XNU branch and build a real `kernel.gsi` with `MACHINE_CONFIG=GSI` and `RC_ProjectName=xnu_libraries`.
2. Obtain an `aosp_arm64` base image matching the taoyao vendor Android generation or newer.
3. Provision NDK/SDK/JDK, `ldid`, `mkapfs`, `avbtool`, e2fsprogs and the XNU cross-toolchain in CI.
4. Run the upstream preflight and all six build layers with `GSI_GPU=none` first.
5. Verify the image, preserve the AVB signing key, and only then attempt DSU installation.
6. Run the upstream read-only phone check before installation; confirm Android version, kernel, dynamic partitions, metadata, free space and DSU support.
7. Test DSU only. Do not flash the GSI to boot, vendor, system, super or vbmeta.

## Status

This audit found useful taoyao-specific source DTS files and board identifiers. It does not yet produce a HakiOS machine profile or a bootable image. No taoyao GSI boot test has been performed.
