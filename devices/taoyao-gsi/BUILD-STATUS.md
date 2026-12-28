# Build status

The branch and CI entry point are prepared. A completed image is **not** claimed yet.

Required external inputs for the reproducible workflow:
1. Android aosp_arm64 ext4 system.img, same Android generation or newer than taoyao's vendor.
2. Matching upstream HakiOS GSI kernel.gsi (arm64, Linux-hosted XNU GSI build).

The upstream GSI source explicitly separates the image builder from the kernel build: kernel.gsi must be supplied to the GSI branch. The workflow therefore fails closed if either input is absent, rather than publishing a fake or incomplete image.

First target is a bootable software-rendered DSU baseline. Hardware acceleration and peripheral support are later porting milestones, not assumed from the device codename alone.
