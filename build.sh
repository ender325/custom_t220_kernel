#!/bin/bash
# builds the kernel and makes the zip for TWRP
# if it stops you can run it again and it continues
cd "$(dirname "$0")/kernel" || exit 1

export PATH=/usr/lib/llvm-19/bin:$PATH
# same names the original kernel was built with
export KBUILD_BUILD_USER=nobody KBUILD_BUILD_HOST=android-build

M="make O=../out ARCH=arm64 LLVM=1 LLVM_IAS=1 CC=clang python=python3 PYTHON=python3"
M="$M CLANG_TRIPLE=aarch64-linux-gnu- CROSS_COMPILE=aarch64-linux-gnu-"

# the FinaSU version is 30000 + the number of commits
COMMITS=$(git -C KernelSU rev-list --count HEAD)
# trust the signature of the FinaSU manager app
M="$M KSU_EXPECTED_SIZE2=0x2cc KSU_SECOND_SIGNATURE_RELEASE=1 KSU_GIT_VERSION=$COMMITS"
M="$M KSU_EXPECTED_HASH2=2d89b50aaf1db013c2b6738f973f48b62ea21a3a8d7216bfec3521065d448458"

# settings of the original kernel plus the root options
mkdir -p ../out
cp ../stock-config.txt ../out/.config
./scripts/kconfig/merge_config.sh -m -O ../out ../out/.config arch/arm64/configs/finasu.config || exit 1
$M olddefconfig || exit 1
$M -j$(nproc) || exit 1

cd ..
./check.sh || exit 1

cp out/arch/arm64/boot/Image.gz ak3/ || exit 1
rm -f T220-FinaSU.zip
(cd ak3 && zip -q9 -r ../T220-FinaSU.zip . -x '.git*') || exit 1
echo "done, flash T220-FinaSU.zip in TWRP"
