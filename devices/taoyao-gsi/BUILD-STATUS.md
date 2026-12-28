# Build status

## Repository work completed

- Branch: `taoyao-gsi`; the original `common` branch is unchanged.
- Target profile: Xiaomi 12 Lite, `taoyao`, Qualcomm SM7325, ARM64, Adreno 642L.
- CI: `.github/workflows/taoyao-gsi.yml` checks out the upstream `gsi` image builder, prepares its toolchain, unpacks the supplied IPSW, builds the GSI layers, runs the upstream image verifier, and publishes the image plus checksums.
- Rendering mode: `GSI_GPU=none` for the first bring-up; hardware acceleration is deliberately disabled until tested.

## Inputs still required to execute the build

1. An unpacked ext4 `aosp_arm64/system.img` matching or newer than the Android release of taoyao's vendor partition.
2. A matching ARM64 `kernel.gsi`, built from the separate upstream `HackiOS-GSI-source.tar.xz` kernel source archive.
3. iOS 27.2 IPSW, build `24B119`, for the phone-download setup recipe.
4. A ZIP containing the user-supplied `iPhoneOS16.5.sdk`. It is not committed to this repository.

The upstream `gsi` branch explicitly states that its image builder does not contain the XNU kernel sources and expects `GSI_KERNEL=FILE`. Therefore this workflow currently assembles the image from a supplied `kernel.gsi`; it does **not** compile the kernel source archive. The separate kernel build remains a distinct task.

## Device validation gates

Before attempting DSU installation, confirm on the actual Android system:
- `uname -m` is `aarch64`.
- Linux is 5.4 or newer; if the CPU has pointer authentication, Linux 5.13 or newer is required.
- Vendor API is 31 or newer.
- Bootloader is unlocked, dynamic partitions and `/metadata` are present, and the DSU checks pass.
- At least 27 GB free space is available for the GSI and its 24 GB userdata allocation.

The first install must use DSU Sideloader or the upstream install script. **Never fastboot-flash this GSI.** The upstream documentation says the image has not yet been booted on a phone from this newer tree; a successful CI build is not proof of taoyao boot compatibility.

No completed image is claimed until GitHub Actions succeeds and the resulting image passes `gsi/build.sh verify`.
