# Xiaomi 12 Lite (taoyao) — HakiOS GSI profile

Target: Xiaomi 12 Lite, Qualcomm SM7325 (Snapdragon 778G), Yupik platform, Adreno 642L, arm64.

This is a **DSU GSI port**, not the older UEFI/APFS boot-chain experiment. It must not replace the phone's boot, vendor, vbmeta, or super partitions. The image is installed through Android Dynamic System Updates (DSU); rebooting returns to the installed Android system.

## Current port status

- Architecture: arm64 — expected compatible.
- Upstream source audit: the source archive contains generic SM7325/Adreno 642L defaults and a Xiaomi POCO X5 Pro (`redwood`) board profile, but no `taoyao` board/product profile. The upstream README requires board-specific `board.dts` and `soc.dtsi` for a new phone. Do not treat the redwood profile as a taoyao device tree or flash-ready configuration.
- Linux baseline: upstream GSI documents Linux 5.4 or newer; taoyao reports Linux 5.4.x — expected compatible.
- Android vendor: Android 12 or newer is required; validate the actual vendor API on the phone before install.
- CPU: Snapdragon 778G Kryo cores — the upstream GSI's ARMv8.2 requirement needs runtime confirmation.
- GPU: Adreno 642L (A635-family lineage). Start with GSI_GPU=none (software rendering). Do not enable Arcturus/Metal until its GPU ID and driver path have been validated on this exact device.
- Device services: Wi-Fi, audio, touch, sensors, Bluetooth, camera and telephony are not certified for taoyao. The upstream project explicitly documents important limitations; this port makes no claim of cellular, emergency-call, camera, or GPU support.

## Device-porting blocker

The SM7325 family match is encouraging, but SoC identity is not board identity. Taoyao-specific device-tree and board data must be validated before generating a device boot image. Display, panel, touch, UFS, regulators, GPIO/interrupt routing, boot image metadata and partition layout cannot safely be inherited from redwood by assumption.

## Build strategy

The upstream gsi branch is the authoritative GSI implementation. This repository keeps its existing common branch untouched and adds a reproducible CI entry point on taoyao-gsi. CI checks out that upstream branch, then builds an image in phone-download mode (GSI_IOS=phone) so no Apple IPSW or Apple system image is committed or embedded by this repository.

The build requires two externally hosted inputs:
- GSI_BASE_URL: an unpacked ext4 aosp_arm64 Android GSI system image matching or newer than taoyao's vendor.
- GSI_KERNEL_URL: a kernel.gsi built from the matching upstream HakiOS GSI kernel source revision.

These are intentionally workflow inputs, not guessed download URLs. Never use a kernel.gsi built for a different architecture or an unrelated XNU revision. CI verifies the output image and publishes SHA-256 checksums.

## Installation safety

Use DSU Sideloader or the upstream gsi/install.sh procedure only after the upstream compatibility checks pass. Do not fastboot-flash the GSI image. Back up first, keep the stock boot/vendor firmware available, and ensure there is enough free /data space. Upstream documents root/ADB access and an unlocked bootloader as requirements.
