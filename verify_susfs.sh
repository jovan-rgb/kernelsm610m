#!/bin/bash
# SUSFS Integration Verification Script
# Checks completeness of SUSFS implementation

echo "=== KernelSU SUSFS Integration Verification ==="
echo ""

KERNEL_DIR="/root/kernel/kernelsm610m"
ISSUES=0
CHECKS=0

check_file() {
    local file=$1
    local desc=$2
    CHECKS=$((CHECKS + 1))
    
    if [ -f "$file" ]; then
        echo "[✓] $desc"
        echo "    → $file"
        return 0
    else
        echo "[✗] $desc"
        echo "    → $file (MISSING)"
        ISSUES=$((ISSUES + 1))
        return 1
    fi
}

check_config_option() {
    local file=$1
    local option=$2
    local desc=$3
    CHECKS=$((CHECKS + 1))
    
    if grep -q "$option" "$file" 2>/dev/null; then
        echo "[✓] $desc"
        echo "    → $option found in $(basename $file)"
        return 0
    else
        echo "[✗] $desc"
        echo "    → $option NOT found in $(basename $file)"
        ISSUES=$((ISSUES + 1))
        return 1
    fi
}

check_directory() {
    local dir=$1
    local desc=$2
    CHECKS=$((CHECKS + 1))
    
    if [ -d "$dir" ]; then
        local count=$(find "$dir" -type f | wc -l)
        echo "[✓] $desc"
        echo "    → $dir ($count files)"
        return 0
    else
        echo "[✗] $desc"
        echo "    → $dir (MISSING)"
        ISSUES=$((ISSUES + 1))
        return 1
    fi
}

# ===== Core Files =====
echo "--- Core SUSFS Files ---"
check_file "$KERNEL_DIR/include/linux/susfs.h" "SUSFS public interface header"
check_file "$KERNEL_DIR/include/linux/susfs_def.h" "SUSFS definitions header"
check_file "$KERNEL_DIR/fs/susfs.c" "SUSFS core implementation"
echo ""

# ===== KernelSU Module =====
echo "--- KernelSU Module ---"
check_directory "$KERNEL_DIR/KernelSU-RKSU" "KernelSU-RKSU module directory"
check_file "$KERNEL_DIR/KernelSU-RKSU/Kconfig" "KernelSU Kconfig"
check_file "$KERNEL_DIR/KernelSU-RKSU/Kconfig.susfs" "SUSFS Kconfig"
check_file "$KERNEL_DIR/KernelSU-RKSU/Makefile" "KernelSU Makefile"
echo ""

# ===== Build System Integration =====
echo "--- Build System Integration ---"
check_config_option "$KERNEL_DIR/fs/Makefile" "CONFIG_KSU_SUSFS" "SUSFS in fs/Makefile"
check_config_option "$KERNEL_DIR/KernelSU-RKSU/Kconfig" "KernelSU SUSFS" "SUSFS options in KConfig"
check_file "$KERNEL_DIR/build_susfs_gaming.sh" "SUSFS gaming build script"
check_file "$KERNEL_DIR/android16_susfs_config.txt" "Android 16 SUSFS config"
echo ""

# ===== Build Scripts =====
echo "--- Build & Configuration Scripts ---"
check_file "$KERNEL_DIR/build.sh" "Standard build script"
check_file "$KERNEL_DIR/build_gaming.sh" "Gaming build script"
check_file "$KERNEL_DIR/gaming_tuner.sh" "Gaming tuner script"
check_file "$KERNEL_DIR/gaming_tweaks.conf" "Gaming tweaks config"
echo ""

# ===== Documentation =====
echo "--- Documentation ---"
check_file "$KERNEL_DIR/GAMING_OPTIMIZATION.md" "Gaming optimization guide"
check_file "$KERNEL_DIR/SUSFS_INTEGRATION.md" "SUSFS integration guide"
echo ""

# ===== Configuration Verification =====
echo "--- Configuration Options Verification ---"
check_config_option "$KERNEL_DIR/android16_susfs_config.txt" "CONFIG_KSU=y" "KernelSU enabled"
check_config_option "$KERNEL_DIR/android16_susfs_config.txt" "CONFIG_KSU_SUSFS=y" "SUSFS main feature"
check_config_option "$KERNEL_DIR/android16_susfs_config.txt" "CONFIG_KSU_SUSFS_SUS_PATH=y" "Path hiding"
check_config_option "$KERNEL_DIR/android16_susfs_config.txt" "CONFIG_KSU_SUSFS_SUS_MOUNT=y" "Mount hiding"
check_config_option "$KERNEL_DIR/android16_susfs_config.txt" "CONFIG_KSU_SUSFS_SUS_KSTAT=y" "Stat spoofing"
check_config_option "$KERNEL_DIR/android16_susfs_config.txt" "CONFIG_KSU_SUSFS_SPOOF_UNAME=y" "Uname spoofing"
check_config_option "$KERNEL_DIR/android16_susfs_config.txt" "CONFIG_GENERIC_KERNEL_IMAGE=n" "Non-GKI mode"
check_config_option "$KERNEL_DIR/android16_susfs_config.txt" "CONFIG_ANDROID_MAJOR_VERSION=16" "Android 16 QPR1"
echo ""

# ===== Code Quality Checks =====
echo "--- Code Quality Checks ---"
if grep -q "susfs_is_inode_sus_path" "$KERNEL_DIR/fs/susfs.c" 2>/dev/null; then
    CHECKS=$((CHECKS + 1))
    echo "[✓] SUSFS core functions implemented"
else
    CHECKS=$((CHECKS + 1))
    ISSUES=$((ISSUES + 1))
    echo "[✗] SUSFS core functions missing"
fi

if [ -f "$KERNEL_DIR/include/linux/susfs_def.h" ]; then
    defines=$(grep -c "^#define" "$KERNEL_DIR/include/linux/susfs_def.h" 2>/dev/null || echo 0)
    CHECKS=$((CHECKS + 1))
    echo "[✓] SUSFS definitions: $defines macro definitions"
else
    CHECKS=$((CHECKS + 1))
    ISSUES=$((ISSUES + 1))
    echo "[✗] SUSFS definitions file missing"
fi

echo ""

# ===== KernelSU Source Files =====
echo "--- KernelSU Source Files ---"
if [ -d "$KERNEL_DIR/KernelSU-RKSU" ]; then
    srccount=$(find "$KERNEL_DIR/KernelSU-RKSU" -name "*.c" | wc -l)
    headercount=$(find "$KERNEL_DIR/KernelSU-RKSU" -name "*.h" | wc -l)
    CHECKS=$((CHECKS + 1))
    echo "[✓] KernelSU source files: $srccount .c files, $headercount .h files"
else
    CHECKS=$((CHECKS + 1))
    ISSUES=$((ISSUES + 1))
    echo "[✗] KernelSU source directory missing"
fi

echo ""
echo "=== Summary ==="
echo "Total checks: $CHECKS"
echo "Passed: $((CHECKS - ISSUES))"
echo "Failed: $ISSUES"
echo ""

if [ $ISSUES -eq 0 ]; then
    echo "✓ All SUSFS integration components verified successfully!"
    echo ""
    echo "Next steps:"
    echo "1. cd /root/kernel/kernelsm610m"
    echo "2. chmod +x build_susfs_gaming.sh"
    echo "3. ./build_susfs_gaming.sh"
    echo "4. Select device codename (sweet, courbet, etc.)"
    exit 0
else
    echo "✗ Some components are missing or misconfigured."
    echo "Please review the failed checks above."
    exit 1
fi
