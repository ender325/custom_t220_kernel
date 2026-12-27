# Changelog

## Build 3 - Linux 4.19.337

Changes since the first version (Build 1).

### Linux
- Updated from 4.19.325 to 4.19.337. The last official version is 4.19.325, the newer ones are unofficial
  and come from [ssch71/kernel-lts](https://github.com/ssch71/kernel-lts).
- 1388 changes, mostly security and bug fixes. All of them are listed in `linux-4.19.337.txt`.
- The storage code (ext4, f2fs, jbd2, fuse, md, mmc, scsi and block) is still the 4.19.325 one, to keep your data safe.
  The newer fixes for it are not included. The USB gadget code is also the old one.
- Fixed a bug of the new version that stopped Wi-Fi from turning on. The kernel refused to send the list of
  Wi-Fi devices to Android because the reply was bigger than the buffer of wificond.

### Speed
- Built for speed (O2) instead of small size, and tuned for the Cortex-A53 cores of the tablet.
- Faster system calls. Before, every app used the slow path that only root apps need.
- The function tracer and the debug options of NTFS and the MediaTek storage encryption are off.
- CPU frequency statistics are on, so apps can show how long each speed is used.

### Games and scheduler
- MediaTek frame pacing (FPSGO) now gets the finished frames of the app on the screen.
  Turn it off with `echo 0 > /sys/module/fpsgo_main/parameters/ged_tgid`, and on again with `-1`.
- FPSGO measures the time of the render thread with the scheduler.
- CPU limits asked by Android (uclamp) are matched to real CPU speeds.
- The CPU governor (schedutil) can change a speed request that is still waiting.

### Security
- The free memory lists are in random order and protected (SLAB_FREELIST_RANDOM and SLAB_FREELIST_HARDENED).

### Root
- FinaSU v2.2.0, SUSFS v2.4.0 and NoMount v2.4.0-5, the same versions as before.
- FinaSU and SUSFS do not write normal messages to the kernel log anymore.

### Small fixes
- CMA: memory is not requested from an area that is not ready.
- cpufreq: a CPU policy is prepared before it is shown in /sys.
- OPP: high frequencies are not cut when they are read from the device tree.
- Memory reclaim tells RCU that it is still working.
- HID: empty reports are rejected.
- MMC: a reference is released when a card fails to register.

### Crash messages
- When Android's init process crashes, the reason is saved in the kernel log. Only init can write there.

## Build 1 - Linux 4.19.325

- First version, from the kernel source of the LineageOS 22.2 build.
- FinaSU v2.2.0 (33457), SUSFS v2.4.0 and NoMount v2.4.0-5.
- FinaSU works without kprobes, because they crash this kernel at boot.
- Fixed the crash after typing the lock screen PIN.
- Fixed "Unsupported" in the FinaSU Manager.
- Fixed SUSFS not showing in the FinaSU Manager.
- The kernel version is shown as normal, without extra text.
