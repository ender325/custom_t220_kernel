#!/bin/bash
# downloads the sources and applies the patches (Ubuntu 24.04 or WSL)
# the versions of FinaSU, SUSFS and NoMount are in the versions folder
cd "$(dirname "$0")" || exit 1
rm -rf kernel susfs nomount ak3 out

sudo apt-get update || exit 1
sudo apt-get install -y git make gcc bc bison flex libssl-dev libelf-dev python3 zip patch \
    gcc-aarch64-linux-gnu clang-19 lld-19 llvm-19 || exit 1

# the exact source of the LineageOS kernel on the tablet
git init -q kernel || exit 1
cd kernel || exit 1
git fetch --depth 1 https://github.com/gta7lite/android_kernel_samsung_mt6765 90c3c5636a718492983ebda5614184633973685a || exit 1
git checkout -q FETCH_HEAD || exit 1
cd ..

# SUSFS
git clone -q https://github.com/XiaoMoDian/Susfs_and_Nomount-patch susfs || exit 1
git -C susfs checkout -q "$(cat versions/susfs)" || exit 1
patch -d kernel -p1 -F3 --no-backup-if-mismatch < susfs/4.19/kernel-4.19.patch || exit 1

# NoMount
git clone -q https://github.com/maxsteeel/nomount nomount || exit 1
git -C nomount checkout -q "$(cat versions/nomount)" || exit 1
mkdir -p kernel/fs/nomount
cp nomount/kernel/src/* kernel/fs/nomount/ || exit 1

# what this tablet needs
git -C kernel apply ../patches/tablet.patch || exit 1
# speed, frame pacing, crash messages and memory protection
git -C kernel apply ../patches/extra.patch || exit 1
# Linux 4.19.337 without its storage code
git -C kernel apply ../patches/linux-4.19.337.patch || exit 1
# newer network default and no exfat debug messages
git -C kernel apply ../patches/speed.patch || exit 1
# Linux 4.19.338 without its storage code
git -C kernel apply ../patches/linux-4.19.338.patch || exit 1

# FinaSU, the full history is needed because the version is the number of commits
git clone -q https://github.com/LyraVoid/FinaSU kernel/KernelSU || exit 1
git -C kernel/KernelSU checkout -q "$(cat versions/finasu)" || exit 1
git -C kernel/KernelSU apply --3way ../../patches/finasu.patch || exit 1
ln -s ../KernelSU/kernel kernel/drivers/kernelsu
touch kernel/.scmversion

# makes the zip that TWRP flashes
git clone -q https://github.com/osm0sis/AnyKernel3 ak3 || exit 1
git -C ak3 checkout -q 41f04bdb4ee30a44e429c2c1131d5e8bb32b15f1 || exit 1
cp anykernel.sh ak3/

echo "ready, now run ./build.sh"
