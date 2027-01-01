# SM-T220 kernel with FinaSU, SUSFS and NoMount

Kernel for the Samsung Galaxy Tab A7 Lite Wi-Fi (SM-T220, gta7litewifi).

> **Only for LineageOS 22.2 (Android 15).** It was only tested on the unofficial gta7litewifi build of it,
> with the T220XXSAEYE4 firmware.
>
> **Do not flash it on:**
> - stock Samsung firmware (One UI)
> - GSIs
> - other ROMs or other Android versions
> - the LTE models (SM-T225 and SM-T227U)
>
> It is made from the kernel source of that LineageOS build, so on anything else the tablet may not boot.
> Back up your boot partition in TWRP first. If it does not boot, restore that backup.

Download the newest "Build" from Releases and flash the zip in TWRP.
Keep your original boot.img so you can go back. You flash it at your own risk.

## Folders and files

| File | What it is |
|---|---|
| versions/ | version of FinaSU, SUSFS and NoMount that gets built |
| patches/finasu.patch | makes FinaSU work on kernel 4.19 without kprobes |
| patches/tablet.patch | changes to the tablet's kernel source |
| patches/extra.patch | speed, frame pacing, crash messages and memory protection |
| patches/linux-4.19.337.patch | Linux 4.19.337 from https://github.com/ssch71/kernel-lts without the storage code |
| patches/speed.patch | CUBIC networking and no exFAT debug messages |
| patches/linux-4.19.338.patch | Linux 4.19.338, it goes on top of 4.19.337 |
| CHANGELOG.md | what changed in the newest build, it goes in the release notes |
| linux-4.19.337.txt | every Linux change from 4.19.326 to 4.19.337 |
| linux-4.19.338.txt | every Linux change in 4.19.338 |
| stock-config.txt | settings of the original kernel |
| setup.sh | downloads the sources and applies the patches |
| build.sh | builds the kernel and makes the zip |
| check.sh | looks for the mistakes that broke older versions |
| update.sh | looks for a new version of one part |

## Updates

Open the Actions tab, click "Look for updates" and then "Run workflow".
GitHub looks for new versions. Each new version gets its own test build and an issue here:

- **It builds:** the issue has a link to the test zip and a link to merge it. Test it on the tablet first.
- **It does not build:** the issue has the end of the log. The patches need changes for that version.

Nothing changes in main by itself. When you merge an update, a normal build is made.
You can also start a normal build by hand in the Actions tab.
Write what changed in CHANGELOG.md before you make a build.

## Build it on a PC

Ubuntu 24.04 or WSL, about 20 GB of free space, and keep the folder inside WSL (not in /mnt/c).

    ./setup.sh
    ./build.sh

## Things to remember when fixing the patches

- Use this exact kernel source. The gta7lite ot8 source boots but restarts after about 40 seconds.
- Do not use kprobes, they crash this kernel at boot. These are normal calls instead:
  - `ksu_reboot_hook` in kernel/reboot.c (connects the Manager)
  - `ksu_handle_input_handle_event` in drivers/input/input.c (safe mode keys)
  - `ksu_avc_spoof_hook` in security/selinux/avc.c
  - `ksu_tp_change_begin` and `ksu_tp_change_end` in kernel/tracepoint.c (without them every app is slowed down)
- With SUSFS on, FinaSU skips the setresuid hook. It has to stay on or the Manager says "Unsupported".
- `ksu_handle_sys_reboot` has to be called in kernel/reboot.c or the Manager does not show SUSFS.
- patch_memory.c needs the change for section mappings (pmd_sect).
- If the Manager says "Unsupported" after an update, maybe the app is signed with another key.
  Then `KSU_EXPECTED_SIZE2` and `KSU_EXPECTED_HASH2` in build.sh have to change.
- Only init can write its own messages to the kernel log (devkmsg_write in kernel/printk/printk.c).
  They are there to find crashes.
- Linux 4.19.337 needs the fix in `netlink_dump` (net/netlink/af_netlink.c) or Wi-Fi does not turn on.
- The storage code (ext4, f2fs, mmc, block, fuse) is still the 4.19.325 one, so the newer fixes for it are not here.

## Credits

- Kernel: [gta7lite/android_kernel_samsung_mt6765](https://github.com/gta7lite/android_kernel_samsung_mt6765)
- FinaSU: [LyraVoid/FinaSU](https://github.com/LyraVoid/FinaSU), and [XiaoMoDian/finasu](https://github.com/XiaoMoDian/finasu) for the 4.19 changes
- SUSFS: [simonpunk/susfs4ksu](https://gitlab.com/simonpunk/susfs4ksu), patch from [XiaoMoDian/Susfs_and_Nomount-patch](https://github.com/XiaoMoDian/Susfs_and_Nomount-patch)
- NoMount: [maxsteeel/nomount](https://github.com/maxsteeel/nomount)
- Frame pacing and small fixes: [senposage/T227U-KernelSU-Next](https://github.com/senposage/T227U-KernelSU-Next)
- [AnyKernel3](https://github.com/osm0sis/AnyKernel3)

The kernel patches are GPL-2.0, like the kernel.
