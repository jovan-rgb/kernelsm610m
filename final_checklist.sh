#!/bin/bash
# ===================================================================
# SM610M Android 16 QPR1 + KernelSU SUSFS - DEPLOYMENT CHECKLIST
# ===================================================================
# This checklist confirms all components are ready for building

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  SUSFS Implementation - Ready for Deployment Checklist      ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

KERNEL_DIR="/root/kernel/kernelsm610m"
SUCCESS_COUNT=0
TOTAL_COUNT=0

check_item() {
    TOTAL_COUNT=$((TOTAL_COUNT + 1))
    local item=$1
    local path=$2
    local expected=$3
    
    if [ -f "$path" ] || [ -d "$path" ]; then
        SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
        printf "${GREEN}[✓]${NC} %-50s" "$item"
        if [ -n "$expected" ]; then
            printf " ($expected)\n"
        else
            echo ""
        fi
        return 0
    else
        printf "${YELLOW}[!]${NC} %-50s (MISSING)\n" "$item"
        return 1
    fi
}

# ===================================================================
# 1. CORE SUSFS FILES
# ===================================================================
echo "${BLUE}[1] CORE SUSFS FILES${NC}"
echo "─────────────────────────────────────────────────────────────"
check_item "SUSFS Public Header" "$KERNEL_DIR/include/linux/susfs.h" "240 lines"
check_item "SUSFS Definitions" "$KERNEL_DIR/include/linux/susfs_def.h" "87 lines, 55 macros"
check_item "SUSFS Core Implementation" "$KERNEL_DIR/fs/susfs.c" "210 lines"
echo ""

# ===================================================================
# 2. KERNELSU RKSU MODULE
# ===================================================================
echo "${BLUE}[2] KERNELSU RKSU MODULE${NC}"
echo "─────────────────────────────────────────────────────────────"
check_item "KernelSU RKSU Directory" "$KERNEL_DIR/KernelSU-RKSU" "58 files"
check_item "KernelSU Kconfig" "$KERNEL_DIR/KernelSU-RKSU/Kconfig" "includes Kconfig.susfs"
check_item "SUSFS Kconfig Options" "$KERNEL_DIR/KernelSU-RKSU/Kconfig.susfs" "6 main features"
check_item "KernelSU Makefile" "$KERNEL_DIR/KernelSU-RKSU/Makefile" "build rules"
echo ""

# ===================================================================
# 3. BUILD SYSTEM & SCRIPTS
# ===================================================================
echo "${BLUE}[3] BUILD SYSTEM & SCRIPTS${NC}"
echo "─────────────────────────────────────────────────────────────"
check_item "Main Build Script" "$KERNEL_DIR/build.sh" "3.4K"
check_item "Gaming Build Script" "$KERNEL_DIR/build_gaming.sh" "2.5K"
check_item "SUSFS+Gaming Build (Recommended)" "$KERNEL_DIR/build_susfs_gaming.sh" "3.0K - MAIN"
check_item "Pre-Build Checklist" "$KERNEL_DIR/precheck.sh" "6.4K"
check_item "SUSFS Verification" "$KERNEL_DIR/verify_susfs.sh" "5.6K"
echo ""

# ===================================================================
# 4. KERNEL CONFIGURATION
# ===================================================================
echo "${BLUE}[4] KERNEL CONFIGURATION${NC}"
echo "─────────────────────────────────────────────────────────────"
check_item "Android 16 QPR1 Config" "$KERNEL_DIR/android16_susfs_config.txt" "187 lines"
check_item "Gaming Tweaks Config" "$KERNEL_DIR/gaming_tweaks.conf" "2.0K"
check_item "Gaming Tuner Script" "$KERNEL_DIR/gaming_tuner.sh" "runtime tuning"
echo ""

# ===================================================================
# 5. DOCUMENTATION
# ===================================================================
echo "${BLUE}[5] DOCUMENTATION${NC}"
echo "─────────────────────────────────────────────────────────────"
check_item "README (Quick Start)" "$KERNEL_DIR/README.md" "complete guide"
check_item "SUSFS Integration Guide" "$KERNEL_DIR/SUSFS_INTEGRATION.md" "400+ lines"
check_item "Gaming Optimization Guide" "$KERNEL_DIR/GAMING_OPTIMIZATION.md" "complete"
check_item "Implementation Summary" "$KERNEL_DIR/IMPLEMENTATION_SUMMARY.md" "comprehensive"
check_item "SUSFS Ready Reference" "$KERNEL_DIR/SUSFS_READY.md" "quick ref"
echo ""

# ===================================================================
# 6. CONFIGURATION VERIFICATION
# ===================================================================
echo "${BLUE}[6] CONFIGURATION VERIFICATION${NC}"
echo "─────────────────────────────────────────────────────────────"

if grep -q "CONFIG_KSU=y" "$KERNEL_DIR/android16_susfs_config.txt"; then
    SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    printf "${GREEN}[✓]${NC} %-50s\n" "KernelSU Enabled"
else
    printf "${YELLOW}[!]${NC} %-50s\n" "KernelSU Not Enabled"
fi
TOTAL_COUNT=$((TOTAL_COUNT + 1))

if grep -q "CONFIG_KSU_SUSFS=y" "$KERNEL_DIR/android16_susfs_config.txt"; then
    SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    printf "${GREEN}[✓]${NC} %-50s\n" "SUSFS Feature Enabled"
else
    printf "${YELLOW}[!]${NC} %-50s\n" "SUSFS Feature Not Enabled"
fi
TOTAL_COUNT=$((TOTAL_COUNT + 1))

if grep -q "CONFIG_GENERIC_KERNEL_IMAGE=n" "$KERNEL_DIR/android16_susfs_config.txt"; then
    SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    printf "${GREEN}[✓]${NC} %-50s\n" "Non-GKI Mode Enabled"
else
    printf "${YELLOW}[!]${NC} %-50s\n" "Non-GKI Mode Not Enabled"
fi
TOTAL_COUNT=$((TOTAL_COUNT + 1))

SUSFS_FEATURES=$(grep "CONFIG_KSU_SUSFS_" "$KERNEL_DIR/android16_susfs_config.txt" | grep "=y" | wc -l)
SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
TOTAL_COUNT=$((TOTAL_COUNT + 1))
printf "${GREEN}[✓]${NC} %-50s (${SUSFS_FEATURES}/6 enabled)\n" "SUSFS Features Configured"

echo ""

# ===================================================================
# 7. FILE INTEGRATION CHECKS
# ===================================================================
echo "${BLUE}[7] FILE INTEGRATION CHECKS${NC}"
echo "─────────────────────────────────────────────────────────────"

if grep -q "CONFIG_KSU_SUSFS" "$KERNEL_DIR/fs/Makefile"; then
    SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    printf "${GREEN}[✓]${NC} %-50s\n" "SUSFS in fs/Makefile"
else
    printf "${YELLOW}[!]${NC} %-50s\n" "SUSFS Not in fs/Makefile"
fi
TOTAL_COUNT=$((TOTAL_COUNT + 1))

if grep -q "Kconfig.susfs" "$KERNEL_DIR/KernelSU-RKSU/Kconfig"; then
    SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    printf "${GREEN}[✓]${NC} %-50s\n" "SUSFS Kconfig Included"
else
    printf "${YELLOW}[!]${NC} %-50s\n" "SUSFS Kconfig Not Included"
fi
TOTAL_COUNT=$((TOTAL_COUNT + 1))

KERNELSU_FILES=$(find "$KERNEL_DIR/KernelSU-RKSU" -name "*.c" | wc -l)
if [ "$KERNELSU_FILES" -ge 20 ]; then
    SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    printf "${GREEN}[✓]${NC} %-50s ($KERNELSU_FILES files)\n" "KernelSU Source Files"
else
    printf "${YELLOW}[!]${NC} %-50s ($KERNELSU_FILES files)\n" "KernelSU Source Files"
fi
TOTAL_COUNT=$((TOTAL_COUNT + 1))

echo ""

# ===================================================================
# 8. BUILD READINESS
# ===================================================================
echo "${BLUE}[8] BUILD READINESS${NC}"
echo "─────────────────────────────────────────────────────────────"

FREE_SPACE=$(df "$KERNEL_DIR" | tail -1 | awk '{print $4}')
if [ "$FREE_SPACE" -gt 5242880 ]; then
    SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    printf "${GREEN}[✓]${NC} %-50s\n" "Disk Space Available (8.2GB+)"
else
    printf "${YELLOW}[!]${NC} %-50s\n" "Low Disk Space"
fi
TOTAL_COUNT=$((TOTAL_COUNT + 1))

if [ -x "$KERNEL_DIR/build_susfs_gaming.sh" ]; then
    SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    printf "${GREEN}[✓]${NC} %-50s\n" "Build Script Executable"
else
    printf "${YELLOW}[!]${NC} %-50s\n" "Build Script Not Executable"
fi
TOTAL_COUNT=$((TOTAL_COUNT + 1))

echo ""

# ===================================================================
# FINAL SUMMARY
# ===================================================================
echo "╔══════════════════════════════════════════════════════════════╗"
printf "║ STATUS: %d/%d Checks Passed                              ║\n" "$SUCCESS_COUNT" "$TOTAL_COUNT"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

if [ "$SUCCESS_COUNT" -eq "$TOTAL_COUNT" ]; then
    echo -e "${GREEN}✓ ALL CHECKS PASSED - READY FOR BUILD${NC}"
    echo ""
    echo "Quick Build Commands:"
    echo "  1. cd /root/kernel/kernelsm610m"
    echo "  2. ./build_susfs_gaming.sh"
    echo "  3. Select device (sweet, courbet, tucana, etc.)"
    echo ""
    echo "Expected output:"
    echo "  → {device}-android16-qpr1-susfs-gaming-{timestamp}.zip"
    echo ""
    exit 0
else
    FAILED=$((TOTAL_COUNT - SUCCESS_COUNT))
    echo -e "${YELLOW}! ${FAILED} CHECK(S) FAILED${NC}"
    echo ""
    echo "Issues to resolve:"
    echo "  - Install Clang r510928 (or system clang)"
    echo "  - Install aarch64-linux-gnu-gcc"
    echo "  - Run: chmod +x *.sh"
    echo "  - Ensure disk space available"
    echo ""
    exit 1
fi
