# Build status

## Repository work

- Target branch: `taoyao-gsi`; the original `common` branch is untouched.
- Target: Xiaomi 12 Lite (`taoyao`), Qualcomm SM7325, ARM64, Adreno 642L.
- First graphics mode remains software rendering (`GSI_GPU=none`).
- Added `.github/workflows/taoyao-upstream-gsi-verify.yml`: downloads the published upstream arm64 GSI, verifies the publisher's SHA-256 and XZ stream, then uploads the exact verified release as a workflow artifact.
- The release-verification workflow is configured to run on a push to this branch when its workflow file changes, and can also be run manually.

## Important distinction: release verification is not a taoyao build

Upstream publishes `HackiOS-GSI-iOS27.2-arm64.img.xz` with SHA-256:

```
1e0526052f11eb77bb7e532b631625b4518a0ae8a1a997cbc290d659fa3ee5b5
```

That is a generic arm64 DSU image. Passing its checksum proves download integrity, not that taoyao boots it or that its hardware works. The upstream installation guide says to use DSU Sideloader and explicitly says not to fastboot-flash it.

## Custom build pipeline: blocked pending real upstream inputs

The earlier `.github/workflows/taoyao-gsi.yml` is not yet a validated custom build. Inspection of the actual upstream `gsi` branch exposed missing prerequisites in that draft:

1. The GSI layer builder expects a ready `GSI_KERNEL=kernel.gsi`; the branch itself does not build that artifact.
2. The Darwin image layer also needs the upstream XNU cross-compiler tree (`xnu-clang`, host Mach-O tools and SDK links). Merely installing Ubuntu LLVM and invoking `makedefs/toolchain.sh` does not create those prerequisites.
3. The workflow's Android SDK component version was pinned to API 35 without matching it to the current upstream Android 17 QPR2 GSI baseline.
4. The IPSW extraction path requires 7-Zip, a working `ipsw` tool, and the upstream's full decrypt/unpack prerequisites. A successful download alone does not establish that the extraction/build works.

The correct custom-build sequence must first provision the exact kernel source/build inputs and cross-compiler dependencies from the upstream GSI build instructions, then pass the upstream `gsi/build.sh check`, build all layers, and pass `gsi/build.sh verify`. I will not mark this as built until those commands pass on a runner.

## Device safety gates

Before any phone test, confirm the actual taoyao vendor Android release, arm64 architecture, kernel version, dynamic partitions, /metadata, free space and DSU support. Use DSU only; never flash this GSI to boot/system/vendor partitions. Keep a stock recovery path available. A successful CI build still does not certify Wi-Fi, audio, touch, display, sensors, GPU, calls or modem support on taoyao.

## Current result

- Upstream release SHA/XZ verification workflow: committed; awaiting Actions execution.
- Custom taoyao-specific GSI build: not yet passed.
- Phone boot test: not yet performed.
