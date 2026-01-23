#!/bin/bash
# Pre-Build Checklist for SM610M Android 16 QPR1 SUSFS Gaming Kernel

echo "╔════════════════════════════════════════════════════════════╗"
echo "║  SM610M Android 16 QPR1 + KernelSU SUSFS - Pre-Build Check║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

KERNEL_DIR="/root/kernel/kernelsm610m"
CHECKS_PASSED=0
CHECKS_TOTAL=0

check() {
    CHECKS_TOTAL=$((CHECKS_TOTAL + 1))
    local result=$1
    local desc=$2
    local detail=$3
    
    if [ "$result" = "✓" ]; then
        CHECKS_PASSED=$((CHECKS_PASSED + 1))
        echo "  ✓ $desc"
    else
        echo "  ✗ $desc"
    fi
    
    if [ -n "$detail" ]; then
        echo "    → $detail"
    fi
}

# ===== System Requirements =====
echo "[ 1 ] System Requirements"
[ -d "$KERNEL_DIR" ] && check "✓" "Kernel directory exists" "$KERNEL_DIR" || check "✗" "Kernel directory missing" ""
command -v make >/dev/null 2>&1 && check "✓" "make installed" || check "✗" "make not found" ""
command -v git >/dev/null 2>&1 && check "✓" "git installed" || check "✗" "git not found" ""
[ -n "$LLVM" ] || [ -f "/home/celeste/aryan/linux-x86/clang-r510928/bin/clang" ] && check "✓" "Clang available" || check "✗" "Clang not found" ""
echo ""

# ===== SUSFS Core Files =====
echo "[ 2 ] SUSFS Core Files"
[ -f "$KERNEL_DIR/include/linux/susfs.h" ] && check "✓" "susfs.h header" "$(wc -l < "$KERNEL_DIR/include/linux/susfs.h") lines" || check "✗" "susfs.h missing" ""
[ -f "$KERNEL_DIR/include/linux/susfs_def.h" ] && check "✓" "susfs_def.h header" "$(grep -c "^#define" "$KERNEL_DIR/include/linux/susfs_def.h") macros" || check "✗" "susfs_def.h missing" ""
[ -f "$KERNEL_DIR/fs/susfs.c" ] && check "✓" "susfs.c implementation" "$(wc -l < "$KERNEL_DIR/fs/susfs.c") lines" || check "✗" "susfs.c missing" ""
echo ""

# ===== KernelSU Integration =====
echo "[ 3 ] KernelSU RKSU Module"
[ -d "$KERNEL_DIR/KernelSU-RKSU" ] && check "✓" "KernelSU directory" "$(find "$KERNEL_DIR/KernelSU-RKSU" -type f | wc -l) files" || check "✗" "KernelSU-RKSU missing" ""
[ -f "$KERNEL_DIR/KernelSU-RKSU/Kconfig" ] && check "✓" "KernelSU Kconfig" || check "✗" "Kconfig missing" ""
[ -f "$KERNEL_DIR/KernelSU-RKSU/Makefile" ] && check "✓" "KernelSU Makefile" || check "✗" "Makefile missing" ""
grep -q "Kconfig.susfs" "$KERNEL_DIR/KernelSU-RKSU/Kconfig" && check "✓" "SUSFS in Kconfig" || check "✗" "SUSFS Kconfig reference missing" ""
echo ""

# ===== Build System =====
echo "[ 4 ] Build System Integration"
grep -q "CONFIG_KSU_SUSFS" "$KERNEL_DIR/fs/Makefile" && check "✓" "SUSFS in fs/Makefile" || check "✗" "SUSFS not in Makefile" ""
[ -x "$KERNEL_DIR/build_susfs_gaming.sh" ] && check "✓" "build_susfs_gaming.sh executable" || check "✗" "build script not executable" ""
[ -f "$KERNEL_DIR/build.sh" ] && check "✓" "build.sh exists" || check "✗" "build.sh missing" ""
[ -f "$KERNEL_DIR/android16_susfs_config.txt" ] && check "✓" "android16_susfs_config.txt" "$(wc -l < "$KERNEL_DIR/android16_susfs_config.txt") lines" || check "✗" "config file missing" ""
echo ""

# ===== Configuration Verification =====
echo "[ 5 ] Kernel Configuration"
grep -q "CONFIG_KSU=y" "$KERNEL_DIR/android16_susfs_config.txt" && check "✓" "KernelSU enabled" || check "✗" "KernelSU not enabled" ""
grep -q "CONFIG_KSU_SUSFS=y" "$KERNEL_DIR/android16_susfs_config.txt" && check "✓" "SUSFS feature enabled" || check "✗" "SUSFS not enabled" ""
grep -q "CONFIG_GENERIC_KERNEL_IMAGE=n" "$KERNEL_DIR/android16_susfs_config.txt" && check "✓" "Non-GKI mode" || check "✗" "Non-GKI not enabled" ""
grep -q "CONFIG_CPU_FREQ_GOV_SCHEDUTIL=y" "$KERNEL_DIR/android16_susfs_config.txt" && check "✓" "Gaming optimizations" || check "✗" "Gaming tweaks missing" ""
echo ""

# ===== Build Support Files =====
echo "[ 6 ] Build Support Files"
[ -f "$KERNEL_DIR/gaming_tweaks.conf" ] && check "✓" "gaming_tweaks.conf" || check "✗" "gaming_tweaks.conf missing" ""
[ -f "$KERNEL_DIR/gaming_tuner.sh" ] && check "✓" "gaming_tuner.sh" || check "✗" "gaming_tuner.sh missing" ""
[ -f "$KERNEL_DIR/SUSFS_INTEGRATION.md" ] && check "✓" "SUSFS documentation" || check "✗" "SUSFS_INTEGRATION.md missing" ""
[ -f "$KERNEL_DIR/GAMING_OPTIMIZATION.md" ] && check "✓" "Gaming documentation" || check "✗" "GAMING_OPTIMIZATION.md missing" ""
echo ""

# ===== Compiler Check =====
echo "[ 7 ] Compiler & Tools"
if [ -f /home/celeste/aryan/linux-x86/clang-r510928/bin/clang ]; then
    CLANG_VERSION=$(/home/celeste/aryan/linux-x86/clang-r510928/bin/clang --version 2>&1 | head -1 | grep -o "version [0-9.]*")
    check "✓" "Clang r510928 available" "$CLANG_VERSION"
else
    check "✗" "Clang r510928 not found" ""
fi

which aarch64-linux-gnu-gcc >/dev/null 2>&1 && check "✓" "ARM64 cross-compiler" || check "✗" "ARM64 compiler missing" ""
echo ""

# ===== Disk Space =====
echo "[ 8 ] Disk Space"
FREE_SPACE=$(df "$KERNEL_DIR" | tail -1 | awk '{print $4}')
if [ "$FREE_SPACE" -gt 5242880 ]; then  # 5GB
    check "✓" "Sufficient disk space" "$(numfmt --to=iec-i --suffix=B $((FREE_SPACE * 1024)))"
else
    check "✗" "Low disk space" "$(numfmt --to=iec-i --suffix=B $((FREE_SPACE * 1024))) available"
fi
echo ""

# ===== Summary =====
echo "╔════════════════════════════════════════════════════════════╗"
printf "║ Pre-Build Check: %d/%d %-40s║\n" "$CHECKS_PASSED" "$CHECKS_TOTAL" "Passed"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

if [ "$CHECKS_PASSED" -eq "$CHECKS_TOTAL" ]; then
    echo "✓ All checks passed! Ready to build."
    echo ""
    echo "Build commands:"
    echo "  1. Complete build (SUSFS + Gaming): ./build_susfs_gaming.sh"
    echo "  2. Standard build: ./build.sh"
    echo ""
    echo "After building, output will be in out/ directory"
    exit 0
else
    FAILED=$((CHECKS_TOTAL - CHECKS_PASSED))
    echo "✗ $FAILED check(s) failed. Please review above."
    exit 1
fi
