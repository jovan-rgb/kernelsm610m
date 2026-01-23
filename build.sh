#!/bin/bash
#
# Compile script for kernel
#

SECONDS=0 # builtin bash timer

# Allowed codenames
ALLOWED_CODENAMES=("sweet" "courbet" "tucana" "toco" "phoenix" "davinci")

# Android version support - default Android 16 QPR1
ANDROID_VERSION=${ANDROID_VERSION:-"16"}

# Prompt user for device codename
read -p "Enter device codename: " DEVICE

# Check if the entered codename is in the allowed list
if [[ ! " ${ALLOWED_CODENAMES[@]} " =~ " ${DEVICE} " ]]; then
    echo "Error: Invalid codename. Allowed codenames are: ${ALLOWED_CODENAMES[*]}"
    exit 1
fi

ZIPNAME="${DEVICE}-android${ANDROID_VERSION}-qpr1-non-gki-$(date '+%Y%m%d-%H%M').zip"

export ARCH=arm64
export KBUILD_BUILD_USER=aryan
export KBUILD_BUILD_HOST=celeste
export PATH="/home/celeste/aryan/linux-x86/clang-r510928/bin/:$PATH"

# Android 16 QPR1 Environment
export ANDROID_MAJOR_VERSION=16
export ANDROID_PATCH_LEVEL=2026-01
export ANDROID_PRODUCT_OUT=out

# Gaming Optimizations
export GAMING_MODE=1
export PERFORMANCE_MODE=maximum
export TOUCH_BOOST_ENABLED=1
export GPU_BOOST_ENABLED=1

if [[ $1 = "-c" || $1 = "--clean" ]]; then
	rm -rf out
	echo "Cleaned output folder"
fi

echo -e "\nStarting non-GKI compilation for $DEVICE (Android 16 QPR1)...\n"
make O=out ARCH=arm64 ${DEVICE}_defconfig
# Apply device-specific non-GKI configs
echo 'CONFIG_GENERIC_KERNEL_IMAGE=n' >> out/.config
echo 'CONFIG_KERNEL_MODULES=y' >> out/.config

# Apply gaming performance optimizations
if [ -f gaming_tweaks.conf ]; then
    echo "[*] Applying gaming performance tweaks..."
    cat gaming_tweaks.conf >> out/.config
fi

# Apply SUSFS + KernelSU configs if available
if [ -f android16_susfs_config.txt ]; then
    echo "[*] Applying SUSFS & KernelSU security configs..."
    grep "^CONFIG_KSU" android16_susfs_config.txt >> out/.config
fi

make O=out ARCH=arm64 olddefconfig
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
    HOSTCFLAGS="-O3"

kernel="out/arch/arm64/boot/Image.gz"
dtbo="out/arch/arm64/boot/dtbo.img"
dtb="out/arch/arm64/boot/dtb.img"

if [ ! -f "$kernel" ] || [ ! -f "$dtbo" ] || [ ! -f "$dtb" ]; then
	echo -e "\nCompilation failed!"
	exit 1
fi

echo -e "\nKernel compiled successfully! Zipping up...\n"

if [ -d "$AK3_DIR" ]; then
	cp -r $AK3_DIR AnyKernel3
else
	if ! git clone -q https://github.com/basamaryan/AnyKernel3 -b master AnyKernel3; then
		echo -e "\nAnyKernel3 repo not found locally and couldn't clone from GitHub! Aborting..."
		exit 1
	fi
fi

# Modify anykernel.sh to replace device names
sed -i "s/device\.name1=.*/device.name1=${DEVICE}/" AnyKernel3/anykernel.sh
sed -i "s/device\.name2=.*/device.name2=${DEVICE}in/" AnyKernel3/anykernel.sh

cp $kernel AnyKernel3
cp $dtbo AnyKernel3
cp $dtb AnyKernel3
cd AnyKernel3
zip -r9 "../$ZIPNAME" * -x .git
cd ..
rm -rf AnyKernel3
echo -e "\nCompleted in $((SECONDS / 60)) minute(s) and $((SECONDS % 60)) second(s) !"
echo "Zip: $ZIPNAME"

if test -z "$(git rev-parse --show-cdup 2>/dev/null)" &&
   head=$(git rev-parse --verify HEAD 2>/dev/null); then
	HASH="$(echo $head | cut -c1-8)"
fi

telegram -f $ZIPNAME -M "Completed in $((SECONDS / 60)) minute(s) and $((SECONDS % 60)) second(s) ! Latest commit: $HASH"
