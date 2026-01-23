#!/bin/bash
#
# Kernel build script dengan SUSFS + Gaming optimizations
# Android 16 QPR1 Non-GKI
#

SECONDS=0

ALLOWED_CODENAMES=("sweet" "courbet" "tucana" "toco" "phoenix" "davinci")

read -p "Enter device codename: " DEVICE

if [[ ! " ${ALLOWED_CODENAMES[@]} " =~ " ${DEVICE} " ]]; then
    echo "Error: Invalid codename. Allowed: ${ALLOWED_CODENAMES[*]}"
    exit 1
fi

ZIPNAME="${DEVICE}-android16-qpr1-susfs-gaming-$(date '+%Y%m%d-%H%M').zip"

export ARCH=arm64
export KBUILD_BUILD_USER=aryan
export KBUILD_BUILD_HOST=celeste
export PATH="/home/celeste/aryan/linux-x86/clang-r510928/bin/:$PATH"

# Android 16 QPR1
export ANDROID_MAJOR_VERSION=16
export ANDROID_PATCH_LEVEL=2026-01

# Performance & Gaming Mode
export GAMING_MODE=1
export PERFORMANCE_MODE=maximum
export TOUCH_BOOST_ENABLED=1
export GPU_BOOST_ENABLED=1

if [[ $1 = "-c" || $1 = "--clean" ]]; then
	rm -rf out
	echo "Cleaned output"
fi

echo -e "\n=== Building Android 16 QPR1 Kernel with SUSFS + Gaming for $DEVICE ===\n"

make O=out ARCH=arm64 ${DEVICE}_defconfig

# Enable core configs
{
    echo 'CONFIG_GENERIC_KERNEL_IMAGE=n'
    echo 'CONFIG_KERNEL_MODULES=y'
    echo ''
    echo '# KernelSU + SUSFS'
    echo 'CONFIG_KSU=y'
    echo 'CONFIG_KSU_DEBUG=n'
    echo 'CONFIG_KSU_SYSCALL_HOOK=y'
    echo 'CONFIG_KSU_SUSFS=y'
    echo 'CONFIG_KSU_SUSFS_SUS_PATH=y'
    echo 'CONFIG_KSU_SUSFS_SUS_MOUNT=y'
    echo 'CONFIG_KSU_SUSFS_SUS_KSTAT=y'
    echo 'CONFIG_KSU_SUSFS_SPOOF_UNAME=y'
    echo 'CONFIG_KSU_SUSFS_HIDE_KSU_SUSFS_SYMBOLS=y'
} >> out/.config

# Gaming optimizations
if [ -f gaming_tweaks.conf ]; then
    echo "[*] Applying gaming tweaks..."
    cat gaming_tweaks.conf >> out/.config
fi

make O=out ARCH=arm64 olddefconfig

echo "[*] Compiling kernel..."
make -j$(nproc) \
    O=out \
    ARCH=arm64 \
    LLVM=1 \
    LLVM_IAS=1 \
    CROSS_COMPILE=aarch64-linux-gnu- \
    CROSS_COMPILE_ARM32=arm-linux-gnueabi- \
    ANDROID_MAJOR_VERSION=16 \
    ANDROID_PATCH_LEVEL=2026-01 \
    KBUILD_CFLAGS_KERNEL="-fno-addrsig -O3 -march=armv8-a+crc" \
    LDFLAGS_vmlinux="-O3" \
    HOSTCFLAGS="-O3" \
    2>&1 | tee build.log

kernel="out/arch/arm64/boot/Image.gz"
dtbo="out/arch/arm64/boot/dtbo.img"
dtb="out/arch/arm64/boot/dtb.img"

if [ ! -f "$kernel" ]; then
	echo -e "\n[ERROR] Compilation failed! Check build.log"
	exit 1
fi

echo -e "\n[+] Kernel compiled! Zipping...\n"

if [ -d "$AK3_DIR" ]; then
	cp -r $AK3_DIR AnyKernel3
else
	git clone -q https://github.com/basamaryan/AnyKernel3 -b master AnyKernel3 || exit 1
fi

sed -i "s/device\.name1=.*/device.name1=${DEVICE}/" AnyKernel3/anykernel.sh
sed -i "s/device\.name2=.*/device.name2=${DEVICE}in/" AnyKernel3/anykernel.sh

cp $kernel AnyKernel3
[ -f "$dtbo" ] && cp $dtbo AnyKernel3
[ -f "$dtb" ] && cp $dtb AnyKernel3

cd AnyKernel3
zip -r9 "../$ZIPNAME" * -x .git
cd ..

echo -e "\n[+] Build complete: $ZIPNAME"
echo -e "[+] Features: Android 16 QPR1 + Non-GKI + KernelSU + SUSFS + Gaming Optimizations"
echo "[*] Build time: $((SECONDS / 60)) minutes"
