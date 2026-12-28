# Build status

## Repository work

- Target branch: `taoyao-gsi`; original `common` branch remains untouched.
- Target: Xiaomi 12 Lite (`taoyao`), Qualcomm SM7325, ARM64, Adreno 642L.
- Initial graphics target: `GSI_GPU=none` (CPU rendering).
- Upstream source archive download and detailed source/config audit passed in [Actions run 52220401808](https://github.com/Dx23456/hakios-xnu-kernel/actions/runs/52220401808).
- Public [taoyao Android device configuration](https://github.com/taoyao-aosp/android_device_xiaomi_taoyao/blob/lineage-24.0/BoardConfig.mk) confirms ARM64/armv8-2a, boot header v3, 4096-byte kernel pages, separate DTBO, A/B partitions, metadata partition and Android shipping API level 31.

## Important correction: this is a generic Android DSU GSI

The upstream [GSI architecture guide](https://github.com/oosexgang/hakios-xnu-kernel/blob/gsi/doc/gsi/gsi.md) explains that XNU runs as a Linux userspace program on the phone's existing Linux kernel. The phone's own boot image and vendor partition remain in place. Therefore a taoyao-specific Darwin `board.dts`/UEFI port is **not** a prerequisite for the generic GSI image. The redwood profile in the source archive is for the separate full-phone product/boot-image path; it must not be copied into a taoyao profile or confused with GSI compatibility.

## taoyao compatibility against published requirements

The upstream internals guide requires ARMv8.2 (Cortex-A55/A75 or newer), and Linux 5.4 or newer for this image. The device diagnostics previously supplied for taoyao report ARM64, Kryo CPU cores and Linux 5.4.x; the public Android device tree reports ARMv8-2a. These are encouraging matches, but the live device state and vendor baseline must be rechecked before installation.

The current upstream GSI build guide says its base must be Google's unpacked `aosp_arm64` system image at the phone vendor's Android release or newer. The latest setup guide describes Android 17 GSI as the install target. Confirm the taoyao vendor Android release and DSU support rather than assuming the custom ROM's displayed Android version is the vendor baseline.

The upstream build guide requires 27 GB free. Keep at least that much available, plus a recovery path. The image has not been booted on a phone from this source tree: upstream explicitly says the full GSI image has not yet been started on any phone. Its latest setup work only reports partial iOS download/installer UI tests on a POCO X5 Pro, not a successful iOS boot.

## Published GSI download

The workflow attempted to fetch `HackiOS-GSI-iOS27.2-arm64.img.xz`, but Google Drive returned its download-quota error ("Too many users have viewed or downloaded this file recently"). This is a hosting restriction, not a checksum mismatch. The repository has not independently verified or mirrored the image.

Advertised upstream SHA-256:

```
1e0526052f11eb77bb7e532b631625b4518a0ae8a1a997cbc290d659fa3ee5b5
```

A checksum pass proves file integrity only, not bootability or device hardware support.

## Custom build pipeline

The existing `.github/workflows/taoyao-gsi.yml` is a draft, not a validated build. Upstream's own `gsi/build.sh` requires:
1. An unpacked Android `aosp_arm64` ext4 base image matching or newer than the taoyao vendor Android release.
2. A separately built `kernel.gsi` from the matching XNU kernel branch; the GSI branch itself does not build it.
3. Android NDK, SDK platform/build-tools and JDK for the host layer.
4. An unpacked iOS IPSW and the complete upstream XNU cross-toolchain/host tools, Rust target, `ldid`, `mkapfs` and other dependencies for the Darwin/phone-setup layer.
5. Successful `gsi/build.sh check`, `gsi/build.sh all` and `gsi/build.sh verify`.

The current draft has not passed these checks. Do not treat a CI job that only downloads or checks source as a completed image build. There is also an upstream branch-interface mismatch to resolve before automating the kernel layer: the GSI branch's `doc/gsi/gsi-internals.md` still documents `makedefs/build.sh`, while the current `common` branch README documents `kernel/build.sh` and the corresponding build environment is under `kernel/`. These branch snapshots cannot simply be treated as one self-contained checkout; the exact matching source revision/build procedure for producing `kernel.gsi` must be established before CI can build it.

## Installation safety

Use DSU only, never fastboot-flash the GSI to boot/system/vendor/vbmeta/super. The upstream guide says DSU Sideloader installs the compressed image directly and asks for at least 24 GB userdata. It also warns that ADB is open as root and the image has no calls, SMS or mobile data (therefore no emergency calls); do not store private data in it.

Before testing, recheck current vendor Android release, kernel version, dynamic partitions, /metadata, free space, DSU support and a stock recovery path.

## Current result

- Upstream source archive inspection: **passed**.
- taoyao baseline comparison: **promising on published CPU/kernel requirements; live vendor/DSU checks pending**.
- Published prebuilt GSI download: **blocked by Google Drive quota**.
- Custom GSI build: **not passed**; upstream kernel/GSI branch build interface needs reconciliation.
- Full GSI boot on any phone from this source tree: **not yet demonstrated upstream**.
- taoyao phone test: **not performed**.

## Latest upstream GSI contract audit (2026-12-28)

The upstream installer source (`gsi/install.sh`) confirms that its `check` operation is read-only and checks the live vendor API, bootloader state, ARM64, 4096-byte pages, kernel/pointer-authentication combination, `/metadata`, `/data` filesystem and device-mapper status, available storage, battery, and the image/tool files. Its `put` and `boot` operations write DSU-managed files under `/data/gsi` and `/metadata/gsi`; they are not fastboot partition flashing. DSU Sideloader remains the documented route when `/data` is on device-mapper.

The upstream setup guide updated 2026-12-26 narrows the first-boot target further: it describes an Android 17 GSI base with at least 24 GB DSU userdata. Its reported POCO X5 Pro testing covered downloading part of the IPSW, preparing an APFS volume, and showing the installer UI/touch/network discovery. It explicitly says the complete GSI image itself has not been started on a phone and the full iOS download has not been completed. This is not a successful device boot.

A new GitHub Actions workflow, `.github/workflows/taoyao-gsi-static-check.yml`, checks shell syntax and selected upstream safety/build-contract assumptions. It is deliberately a **static validation only**: it does not compile XNU, assemble a GSI, download the release image, or prove hardware compatibility. A passing run must not be described as a successful GSI build.

## Upstream image retrieval attempt (2026-12-28)

- Added `.github/workflows/download-upstream-gsi-source.yml`; GitHub Actions downloaded the upstream `gsi` branch archive from the pinned codeload commit and uploaded it as artifact `hakios-gsi-upstream-source` (run 52222390283, success).
- Added `.github/workflows/download-hakios-gsi-image.yml` to retrieve the announced GSI release from its official Google Drive file ID and verify the previously published SHA-256 before artifact publication.
- The corrected downloader reached Google Drive, but Google Drive returned its explicit quota message: "Too many users have viewed or downloaded this file recently." The image was not downloaded and no unverified artifact was published (run 52222789444, failure).
- This is an upstream hosting/rate-limit blocker, not a taoyao build error. The downloader remains in the branch so it can be retried after the quota resets. The upstream public updates indexed through 2026-12-27 say development is continuing and the announced second GSI update is delayed; no verified alternate official mirror was found.
- Do not use a third-party rehost or a file with an unverified checksum. Do not install or flash any image until it is verified and the taoyao DSU requirements have been checked.


## Official GSI kernel-source retrieval (2026-12-28)

The current upstream GSI README identifies `HackiOS-GSI-source.tar.xz` in the official Drive folder `1-q9GpXftPkqYz6uBRm-Do4sS6KbxH7Xz`. This is the separately distributed kernel source needed to produce `kernel.gsi`; the public `gsi` branch explicitly does not contain those kernel sources. Added `.github/workflows/download-hakios-gsi-kernel-source.yml` to retrieve the archive from that official folder, require the exact archive name, verify XZ and tar readability, calculate SHA-256, and publish it as a short-lived Actions artifact. The first Actions attempt (run 52222977125) failed before downloading because gdown 7.0.1 does not support the obsolete `--remaining-ok` option. The workflow was corrected to use the current `gdown --folder` interface and broadened to run on branch pushes; a successful retrieval has not yet been confirmed.

The upstream guide also reports that a complete image was built from this tree and passed `gsi/build.sh verify`, but no image from this tree has been booted on a phone. This is stronger build evidence than the earlier prototype note, but it does not establish a successful phone boot or taoyao support. The GSI's base must be Google's unpacked `aosp_arm64` image at the vendor Android release or newer. The first-boot `GSI_IOS=phone` route additionally needs the official Android 17 GSI base and at least 24 GB DSU userdata.

Current official GSI branch revision: `68f64d993fe71b995cfed7ba39bde7aa262f277c` (2026-12-26). Its README and build guide distinguish three separate inputs: the Android base image, `kernel.gsi` from the separate kernel-source archive, and the host/Darwin layers built from this branch. The current source archive workflow only verifies and preserves the source; it does not yet compile `kernel.gsi`.


## Upstream requirements cross-check (2026-12-28)

The upstream `gsi` README explicitly says that branch contains no kernel sources; `kernel.gsi` must be built from `HackiOS-GSI-source.tar.xz` in the same Drive folder as the image. The folder also contains `SHA256SUMS`. The first folder-wide gdown attempt tried to fetch all three files and failed because Google Drive rate-limited each download. The current workflow now requests only the kernel-source archive and checksum manifest by their individual Drive IDs, verifies the published checksum, then checks XZ/TAR integrity before artifact upload. Latest attempt: Actions run 52223596689 failed because Google Drive returned its download-quota response for the source archive. The corrected workflow command and checksum-verification steps execute, but the archive bytes are not available. The workflow now also has a daily scheduled retry at 02:15 UTC; it will publish an artifact only after the official checksum and archive-integrity checks pass.

The current upstream install guide is stricter than the early announcement: it specifies a dynamic-partition phone, Android 12+ vendor, ARMv8.2 or newer, Linux 5.4+ (5.13+ if the CPU has pointer authentication), 27 GB free space, and Wi-Fi. The device's previously supplied Linux 5.4.302 kernel satisfies the baseline version requirement only if pointer authentication is not present. SM7325/Kryo 670 is expected to satisfy the ARMv8.2 class, but no current on-device CPU feature dump has been validated in this work. Dynamic partitions, actual vendor Android API, free space and pointer-authentication status remain unverified. A custom Android 16 system build alone does not prove the vendor partition's API level.

The upstream build needs Google's unpacked `aosp_arm64` `system.img` at the vendor release or newer, the separately built `kernel.gsi`, Android NDK/SDK and the HakiOS build tree. The safe installation method is DSU Sideloader with at least 24 GB userdata; upstream explicitly says not to flash the image with fastboot. The GSI's root ADB exposure and lack of emergency calling are additional operational risks.


## Request: build `kernel.gsi` (2026-12-28)

**Not built yet — blocked by the official source archive's Google Drive quota.** The latest source retrieval run, 52223665802, failed with Google's "Too many users have viewed or downloaded this file recently" response. No archive bytes or verified checksum manifest were obtained, so there is no source tree from which to compile.

This is a hard source dependency, not a compiler setup issue. Upstream `gsi` branch contains `gsi/kernel/` support code and a layer stub only. Its `gsi/layers/kernel.sh` explicitly accepts a prebuilt `kernel.gsi` via `GSI_KERNEL=FILE`; `doc/gsi/gsi.md` says this branch has no XNU sources and that the kernel's separate source archive/branch builds it. Therefore compiling only the public `gsi` branch cannot produce the kernel.

Do not substitute the regular HakiOS `kernel/build.sh` output from the `common` branch. That build produces `mach.development.bcm2837`, a Mach-O kernel for the native UEFI/phone boot path; it is not the Linux-hosted `kernel.gsi` required by the Android DSU GSI. These artifacts are not interchangeable.

Next action once the official archive is downloadable: verify its published `SHA256SUMS`, inspect its kernel-specific build documentation and toolchain pins, then add a dedicated Actions job to build the GSI kernel and assert that the output is an ARM64 Linux-loadable `kernel.gsi` before publishing it. Until that source arrives, no binary will be fabricated or labelled as a kernel build.


## User-supplied direct GSI image URL test (2026-12-28)

The supplied `drive.usercontent.google.com` direct-download URL was added to the image retrieval workflow. GitHub Actions run 52224552428 fetched only a 2,040-byte HTML response, not an XZ image. The response title was `Google Drive - Quota exceeded` and the page explicitly said too many users had downloaded the file recently. The workflow correctly rejected it before checksum verification and did not publish an artifact.

This URL points to the complete compressed GSI release image, not the separate `HackiOS-GSI-source.tar.xz` archive required to compile `kernel.gsi`. It can help acquire a prebuilt DSU image once the Drive quota clears, but it does not unblock the kernel source build.
