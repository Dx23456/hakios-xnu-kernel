# Xiaomi 12 Lite (taoyao) — HakiOS GSI profile

Target: Xiaomi 12 Lite, Qualcomm SM7325 (Snapdragon 778G), Yupik platform, Adreno 642L, arm64.

This is a **DSU GSI port**, not the older UEFI/APFS boot-chain experiment. It must not replace the phone's boot, vendor, vbmeta, or super partitions. The image is installed through Android Dynamic System Updates (DSU); rebooting returns to the installed Android system.

## Current port status

- Architecture: arm64 — expected compatible.
- Upstream source audit: the archive contains generic SM7325/Adreno 642L defaults and a Xiaomi POCO X5 Pro (`redwood`) full-device profile. That profile is for the separate phone boot-image/product path, not a prerequisite for this generic GSI. Do not copy its board-specific boot settings to taoyao.
- Linux baseline: upstream GSI documents Linux 5.4 or newer; taoyao reports Linux 5.4.x — expected compatible.
- Android vendor: the base must be Google's `aosp_arm64` GSI at the vendor's Android release or newer; confirm the actual vendor API/build on the phone before install. The latest upstream setup guide targets Android 17 GSI.
- CPU: the public taoyao `BoardConfig.mk` specifies `armv8-2a`, matching the upstream ARMv8.2 baseline; confirm the live CPU features with the read-only checker.
- GPU: Adreno 642L (A635-family lineage). Start with GSI_GPU=none (software rendering). Do not enable Arcturus/Metal until its GPU ID and driver path have been validated on this exact device.
- Device services: Wi-Fi, audio, touch, sensors, Bluetooth, camera and telephony are not certified for taoyao. The upstream project explicitly documents important limitations; this port makes no claim of cellular, emergency-call, camera, or GPU support.

## GSI compatibility model

Upstream runs XNU as a Linux userspace program on the phone's existing Linux kernel. The generic DSU image keeps the phone's boot image and vendor partition; it does not require a taoyao-specific UEFI or Darwin board DTS just to start the GSI. Device features still depend on the Android vendor HALs and upstream daemons, and have not been certified on taoyao.

## Build strategy

The upstream gsi branch is the authoritative GSI implementation. This repository keeps its existing common branch untouched and adds a reproducible CI entry point on taoyao-gsi. CI checks out that upstream branch, then builds an image in phone-download mode (GSI_IOS=phone) so no Apple IPSW or Apple system image is committed or embedded by this repository.

The build requires two externally hosted inputs:
- GSI_BASE_URL: an unpacked ext4 aosp_arm64 Android GSI system image matching or newer than taoyao's vendor.
- GSI_KERNEL_URL: a kernel.gsi built from the matching upstream HakiOS GSI kernel source revision.

These are intentionally workflow inputs, not guessed download URLs. Never use a kernel.gsi built for a different architecture or an unrelated XNU revision. CI verifies the output image and publishes SHA-256 checksums.

## Read-only device preflight

Before attempting DSU, run [`taoyao-gsi-preflight.sh`](taoyao-gsi-preflight.sh) from the rooted phone terminal. It only reads properties, CPU/kernel details, mounts, free space and block-device names; it does not flash, mount, install, reboot or modify anything. Save the output and review it before installation. The upstream requirement is at least 27 GB free.

## Installation safety

Use DSU Sideloader or the upstream gsi/install.sh procedure only after the upstream compatibility checks pass. Do not fastboot-flash the GSI image. Back up first, keep the stock boot/vendor firmware available, and ensure there is enough free /data space. Upstream documents root/ADB access and an unlocked bootloader as requirements.
