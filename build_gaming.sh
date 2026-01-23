#!/bin/bash
#
# Gaming Performance Kernel Build Script
#

echo "=============================================="
echo "  Android 16 QPR1 Gaming Kernel Builder"
echo "=============================================="
echo ""

# Apply gaming optimizations to .config
apply_gaming_configs() {
    local config_file="$1"
    
    echo "[*] Applying gaming performance optimizations..."
    
    # CPU & Frequency Scaling
    sed -i 's/CONFIG_CPU_FREQ_DEFAULT_GOV.*/CONFIG_CPU_FREQ_DEFAULT_GOV_SCHEDUTIL=y/' "$config_file"
    
    # I/O Scheduler
    sed -i 's/CONFIG_DEFAULT_IOSCHED.*/CONFIG_DEFAULT_IOSCHED="kyber"/' "$config_file"
    
    # Memory Management
    echo "CONFIG_ZSWAP=y" >> "$config_file"
    echo "CONFIG_TRANSPARENT_HUGEPAGE=y" >> "$config_file"
    
    # GPU Optimization
    echo "CONFIG_DRM_FBDEV_EMULATION=y" >> "$config_file"
    echo "CONFIG_MALI_MIDGARD_DVFS=y" >> "$config_file"
    
    # Scheduler Tuning
    echo "CONFIG_SCHED_TUNE=y" >> "$config_file"
    echo "CONFIG_SCHED_WALT=y" >> "$config_file"
    
    # Remove debug configs
    sed -i 's/CONFIG_DEBUG_FS=.*/CONFIG_DEBUG_FS=n/' "$config_file"
    sed -i 's/CONFIG_FTRACE=.*/CONFIG_FTRACE=n/' "$config_file"
    sed -i 's/CONFIG_DEBUG_INFO=.*/CONFIG_DEBUG_INFO=n/' "$config_file"
    
    echo "[+] Gaming optimizations applied!"
}

# Build gaming kernel
build_gaming_kernel() {
    DEVICE="$1"
    
    echo "[*] Building gaming kernel for $DEVICE..."
    
    make O=out ARCH=arm64 ${DEVICE}_defconfig
    
    # Apply gaming configs
    apply_gaming_configs "out/.config"
    
    # Validate config
    make O=out ARCH=arm64 olddefconfig
    
    echo "[*] Starting compilation..."
    make -j$(nproc) \
        O=out \
        ARCH=arm64 \
        LLVM=1 \
        LLVM_IAS=1 \
        CROSS_COMPILE=aarch64-linux-gnu- \
        CROSS_COMPILE_ARM32=arm-linux-gnueabi- \
        ANDROID_MAJOR_VERSION=16 \
        ANDROID_PATCH_LEVEL=2026-01 \
        KBUILD_CFLAGS_KERNEL="-fno-addrsig -O3"
    
    if [ $? -eq 0 ]; then
        echo "[+] Kernel compiled successfully!"
        return 0
    else
        echo "[-] Compilation failed!"
        return 1
    fi
}

# Main
if [ $# -lt 1 ]; then
    echo "Usage: $0 <device_codename>"
    echo "Example: $0 sweet"
    exit 1
fi

DEVICE="$1"
ALLOWED_CODENAMES=("sweet" "courbet" "tucana" "toco" "phoenix" "davinci")

if [[ ! " ${ALLOWED_CODENAMES[@]} " =~ " ${DEVICE} " ]]; then
    echo "[-] Error: Invalid codename. Allowed: ${ALLOWED_CODENAMES[*]}"
    exit 1
fi

build_gaming_kernel "$DEVICE"
