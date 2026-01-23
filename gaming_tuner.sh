#!/bin/bash
#
# Gaming Kernel Parameter Tuner
# Optimize kernel at runtime for maximum gaming performance
#

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}  Gaming Kernel Parameter Tuner${NC}"
echo -e "${BLUE}======================================${NC}\n"

# Check if device is connected
if ! command -v adb &> /dev/null; then
    echo -e "${RED}[ERROR] ADB not found. Install Android SDK Tools.${NC}"
    exit 1
fi

if [ -z "$(adb devices | grep device)" ]; then
    echo -e "${RED}[ERROR] No ADB device found. Connect your device first.${NC}"
    exit 1
fi

echo -e "${GREEN}[+] Device found!${NC}\n"

# Enable su shell
enable_su() {
    echo -e "${YELLOW}[*] Enabling root shell...${NC}"
    adb shell "su -c 'echo OK'" > /dev/null 2>&1
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}[+] Root access OK${NC}"
        return 0
    else
        echo -e "${RED}[-] Root access required!${NC}"
        return 1
    fi
}

# CPU Governor Tuning
tune_cpu_governor() {
    echo -e "${YELLOW}[*] Tuning CPU Governor...${NC}"
    
    # Set SCHEDUTIL governor
    for i in {0..7}; do
        adb shell "su -c 'echo schedutil > /sys/devices/system/cpu/cpu$i/cpufreq/scaling_governor'" 2>/dev/null
    done
    
    # Set scaling frequencies
    adb shell "su -c 'echo 1000000 > /sys/devices/system/cpu/cpufreq/schedutil/up_rate_limit_us'" 2>/dev/null
    adb shell "su -c 'echo 500000 > /sys/devices/system/cpu/cpufreq/schedutil/down_rate_limit_us'" 2>/dev/null
    
    echo -e "${GREEN}[+] CPU Governor: SCHEDUTIL${NC}"
}

# GPU Optimization
tune_gpu() {
    echo -e "${YELLOW}[*] Tuning GPU...${NC}"
    
    # Set GPU to performance mode
    adb shell "su -c 'echo performance > /sys/class/kgsl/kgsl-3d0/devfreq/governor'" 2>/dev/null
    
    # Set max GPU frequency
    adb shell "su -c 'echo 820000000 > /sys/class/kgsl/kgsl-3d0/devfreq/max_freq'" 2>/dev/null
    
    echo -e "${GREEN}[+] GPU: Performance Mode${NC}"
}

# I/O Scheduler Optimization
tune_io_scheduler() {
    echo -e "${YELLOW}[*] Tuning I/O Scheduler...${NC}"
    
    # Set I/O scheduler to kyber (low latency)
    for dev in sda sdb mmcblk0 mmcblk1; do
        adb shell "su -c 'echo kyber > /sys/block/$dev/queue/scheduler'" 2>/dev/null
    done
    
    # Reduce I/O read-ahead
    adb shell "su -c 'echo 128 > /sys/block/mmcblk0/queue/read_ahead_kb'" 2>/dev/null
    
    echo -e "${GREEN}[+] I/O Scheduler: KYBER${NC}"
}

# Memory Optimization
tune_memory() {
    echo -e "${YELLOW}[*] Tuning Memory...${NC}"
    
    # Disable memory accounting
    adb shell "su -c 'echo 0 > /proc/sys/kernel/cpuacct_enable'" 2>/dev/null
    
    # Reduce memory pressure
    adb shell "su -c 'echo 10 > /proc/sys/vm/swappiness'" 2>/dev/null
    
    # Optimize page cache
    adb shell "su -c 'echo 100 > /proc/sys/vm/vfs_cache_pressure'" 2>/dev/null
    
    echo -e "${GREEN}[+] Memory: Optimized${NC}"
}

# Network Optimization
tune_network() {
    echo -e "${YELLOW}[*] Tuning Network...${NC}"
    
    # Enable TCP nodelay (gaming)
    adb shell "su -c 'echo 1 > /proc/sys/net/ipv4/tcp_nodelay'" 2>/dev/null
    
    # Increase network buffers
    adb shell "su -c 'echo 524288 > /proc/sys/net/core/rmem_max'" 2>/dev/null
    adb shell "su -c 'echo 524288 > /proc/sys/net/core/wmem_max'" 2>/dev/null
    
    # UDP optimization for gaming
    adb shell "su -c 'echo 4096 65535 > /proc/sys/net/ipv4/ip_local_port_range'" 2>/dev/null
    
    echo -e "${GREEN}[+] Network: Gaming Optimized${NC}"
}

# Scheduler Tuning
tune_scheduler() {
    echo -e "${YELLOW}[*] Tuning Kernel Scheduler...${NC}"
    
    # Enable sched boost for interactive tasks
    adb shell "su -c 'echo 1 > /proc/sys/kernel/sched_boost'" 2>/dev/null
    
    # Disable sched autogroup for better control
    adb shell "su -c 'echo 0 > /proc/sys/kernel/sched_autogroup_enabled'" 2>/dev/null
    
    # Set sched latency
    adb shell "su -c 'echo 9000000 > /proc/sys/kernel/sched_latency_ns'" 2>/dev/null
    
    echo -e "${GREEN}[+] Scheduler: Gaming-Tuned${NC}"
}

# Touch Input Boost
tune_input() {
    echo -e "${YELLOW}[*] Tuning Touch Input...${NC}"
    
    # Enable input boost
    adb shell "su -c 'echo 1 > /sys/module/msm_perf/parameters/touchboost'" 2>/dev/null
    
    # Set touch boost frequency
    adb shell "su -c 'echo 1324800 > /sys/module/msm_perf/parameters/touch_perf_freq'" 2>/dev/null
    
    echo -e "${GREEN}[+] Touch Input: Boosted${NC}"
}

# Thermal Management
tune_thermal() {
    echo -e "${YELLOW}[*] Tuning Thermal Management...${NC}"
    
    # Increase thermal threshold
    adb shell "su -c 'echo 50 > /sys/module/thermal_sensor/parameters/core_threshold'" 2>/dev/null
    
    # Enable passive cooling
    adb shell "su -c 'echo 1 > /sys/module/msm_thermal/parameters/enabled'" 2>/dev/null
    
    echo -e "${GREEN}[+] Thermal: High Performance Mode${NC}"
}

# Verbose Mode Settings
verbose_mode() {
    echo -e "${YELLOW}[*] Disabling Verbose Logging...${NC}"
    
    # Disable debug
    adb shell "su -c 'echo 0 > /proc/sys/kernel/printk'" 2>/dev/null
    
    # Disable sched debug
    adb shell "su -c 'echo 0 > /proc/sys/kernel/sched_debug'" 2>/dev/null
    
    echo -e "${GREEN}[+] Verbose: Disabled${NC}"
}

# Apply All Optimizations
apply_all() {
    if ! enable_su; then
        return 1
    fi
    
    echo -e "\n${BLUE}Applying Gaming Optimizations...${NC}\n"
    
    tune_cpu_governor
    tune_gpu
    tune_io_scheduler
    tune_memory
    tune_network
    tune_scheduler
    tune_input
    tune_thermal
    verbose_mode
    
    echo -e "\n${GREEN}======================================${NC}"
    echo -e "${GREEN}  All Optimizations Applied! 🎮${NC}"
    echo -e "${GREEN}======================================${NC}\n"
}

# Main Menu
show_menu() {
    echo -e "${YELLOW}Select optimization:${NC}"
    echo "1) CPU Governor"
    echo "2) GPU"
    echo "3) I/O Scheduler"
    echo "4) Memory"
    echo "5) Network"
    echo "6) Scheduler"
    echo "7) Touch Input"
    echo "8) Thermal"
    echo "9) Verbose Logging"
    echo "0) Apply All"
    echo "q) Quit"
}

# Interactive menu
if [ $# -eq 0 ]; then
    while true; do
        show_menu
        read -p "Enter choice: " choice
        case $choice in
            1) tune_cpu_governor ;;
            2) tune_gpu ;;
            3) tune_io_scheduler ;;
            4) tune_memory ;;
            5) tune_network ;;
            6) tune_scheduler ;;
            7) tune_input ;;
            8) tune_thermal ;;
            9) verbose_mode ;;
            0) apply_all ;;
            q) exit 0 ;;
            *) echo "Invalid choice" ;;
        esac
        echo ""
    done
else
    case $1 in
        all) apply_all ;;
        cpu) tune_cpu_governor ;;
        gpu) tune_gpu ;;
        io) tune_io_scheduler ;;
        mem) tune_memory ;;
        net) tune_network ;;
        sched) tune_scheduler ;;
        input) tune_input ;;
        thermal) tune_thermal ;;
        verbose) verbose_mode ;;
        *) 
            echo "Usage: $0 [all|cpu|gpu|io|mem|net|sched|input|thermal|verbose]"
            exit 1
            ;;
    esac
fi
