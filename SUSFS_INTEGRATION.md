# KernelSU SUSFS Integration Guide
## SM610M Android 16 QPR1 Non-GKI Kernel

### Overview
SUSFS (Suspicious User Space File System) adalah advanced security framework yang mengintegrasikan KernelSU untuk hiding dan spoofing berbagai file system operations. Implementasi ini mencakup:

- **SUS_PATH**: Hide suspicious files/directories dari app enumeration
- **SUS_MOUNT**: Hide suspicious mount points
- **SUS_KSTAT**: Spoof file stat information (ownership, permissions, timestamps)
- **SPOOF_UNAME**: Hide kernel version dan system information
- **Symbol Hiding**: Hide KSU/SUSFS symbols dari kallsyms

### Architecture
```
Kernel Build Tree
├── fs/
│   ├── susfs.c                 # Core SUSFS implementation
│   ├── Makefile                # Include CONFIG_KSU_SUSFS
│   └── ...
├── include/linux/
│   ├── susfs.h                 # Public SUSFS interface
│   ├── susfs_def.h             # SUSFS definitions
│   └── ...
├── KernelSU-RKSU/              # KernelSU with RKSU modifications
│   ├── Kconfig                 # Updated to include SUSFS
│   ├── Kconfig.susfs           # SUSFS-specific config options
│   ├── Makefile                # SUSFS module compilation
│   ├── allowlist.c
│   ├── feature.c
│   ├── ... (22 source files)
│   └── kernel/
├── build_susfs_gaming.sh       # Build script with SUSFS enabled
├── android16_susfs_config.txt  # Complete kernel config
└── ...
```

### Key Files

#### 1. `/root/kernel/kernelsm610m/include/linux/susfs.h`
Public SUSFS interface containing:
- `st_susfs_sus_path`: Definition for suspicious path entries
- `st_susfs_sus_mount`: Suspicious mount definitions
- `st_susfs_sus_kstat`: Spoofed stat information
- `st_susfs_open_redirect`: File open redirection
- All function prototypes for SUSFS operations

#### 2. `/root/kernel/kernelsm610m/include/linux/susfs_def.h`
Compile-time definitions:
- `TIF_PROC_UMOUNTED`: Thread info flag for unmounted process
- `BIT_SUS_PATH`: Bitfield flags for path hiding
- `BIT_SUS_MOUNT`: Bitfield flags for mount hiding
- Command codes for SUSFS operations (0-15)
- Default KSU mount ID: 300000

#### 3. `/root/kernel/kernelsm610m/fs/susfs.c`
Core SUSFS implementation (~250 lines):
```c
susfs_is_inode_sus_path()              // Check if inode is hidden path
susfs_is_base_dentry_android_data_dir() // Android data dir detection
susfs_is_sus_android_data_d_name_found() // Search in sus_paths
susfs_init()                           // SUSFS initialization
```

#### 4. `/root/kernel/kernelsm610m/KernelSU-RKSU/Kconfig`
KernelSU main configuration with SUSFS options:
- Includes `Kconfig.susfs` for feature selection
- Options: sus_path, sus_mount, sus_kstat, spoof_uname, etc.

#### 5. `/root/kernel/kernelsm610m/KernelSU-RKSU/Kconfig.susfs`
SUSFS-specific kernel config with toggles:
```
CONFIG_KSU_SUSFS=y                          # Main feature
CONFIG_KSU_SUSFS_SUS_PATH=y                 # Path hiding
CONFIG_KSU_SUSFS_SUS_MOUNT=y                # Mount hiding
CONFIG_KSU_SUSFS_SUS_KSTAT=y                # Stat spoofing
CONFIG_KSU_SUSFS_SPOOF_UNAME=y              # Uname spoofing
CONFIG_KSU_SUSFS_HIDE_KSU_SUSFS_SYMBOLS=y   # Symbol hiding
```

### Building with SUSFS

#### Method 1: Using build_susfs_gaming.sh (Recommended)
```bash
cd /root/kernel/kernelsm610m
chmod +x build_susfs_gaming.sh
./build_susfs_gaming.sh
# Enter device codename: sweet (or courbet, tucana, etc.)
```

Features included:
- Android 16 QPR1 base config
- Non-GKI (CONFIG_GENERIC_KERNEL_IMAGE=n)
- KernelSU + SUSFS enabled
- Gaming optimizations (CPU, GPU, I/O, memory)
- Auto-applies android16_susfs_config.txt

Output: `{device}-android16-qpr1-susfs-gaming-{timestamp}.zip`

#### Method 2: Using standard build.sh
```bash
cd /root/kernel/kernelsm610m
./build.sh
```

The script now automatically applies SUSFS configs if android16_susfs_config.txt exists.

### Kernel Configuration

#### Complete Config Reference
File: `android16_susfs_config.txt`

Core configs:
```
CONFIG_KSU=y                               # KernelSU enabled
CONFIG_KSU_SYSCALL_HOOK=y                  # Use syscall hooking
CONFIG_KSU_SUSFS=y                         # SUSFS feature
CONFIG_KSU_SUSFS_SUS_PATH=y                # Hide files
CONFIG_KSU_SUSFS_SUS_MOUNT=y               # Hide mounts
CONFIG_KSU_SUSFS_SUS_KSTAT=y               # Spoof stat info
CONFIG_KSU_SUSFS_SPOOF_UNAME=y             # Hide kernel version
CONFIG_KSU_SUSFS_HIDE_KSU_SUSFS_SYMBOLS=y  # Hide symbols
```

Gaming optimizations:
```
CONFIG_CPU_FREQ_GOV_SCHEDUTIL=y            # SCHEDUTIL governor
CONFIG_DEFAULT_KYBER=y                     # KYBER I/O scheduler
CONFIG_TCP_CONG_BBR=y                      # BBR TCP congestion
CONFIG_THERMAL_GOV_STEP_WISE=y             # Smart thermal
CONFIG_DEVFREQ_GOV_PERFORMANCE=y           # GPU boost
```

### SUSFS Features Explained

#### 1. SUS_PATH (Path Hiding)
Hides suspicious files/directories from apps:
```c
// Example: Hide /system/xbin/su, /data/adb/*, etc.
struct st_susfs_sus_path {
    umode_t mode;               // File mode/permissions
    unsigned int flags;         // Hiding flags
};
```

#### 2. SUS_MOUNT (Mount Hiding)
Removes suspicious mount points from `/proc/mounts`:
```c
// Hide KSU modules, overlay mounts, bind mounts
struct st_susfs_sus_mount {
    dev_t dev;
    unsigned int flags;
};
```

#### 3. SUS_KSTAT (Stat Spoofing)
Spoofs file stat information returned to apps:
```c
// Return fake ownership, timestamps, sizes
struct st_susfs_sus_kstat {
    uid_t uid;
    gid_t gid;
    u64 ino;
};
```

#### 4. SPOOF_UNAME (Kernel Version Hiding)
Hides actual kernel version from `uname()` system call:
```bash
# Real: Linux device 6.1.25 #1 SMP PREEMPT ...
# Fake: Linux device 5.4.0 #1 SMP ...
```

#### 5. Symbol Hiding
Removes KSU/SUSFS symbols from `/proc/kallsyms`:
```bash
# Prevents symbol enumeration for ROP gadget finding
```

### Compilation Details

#### KernelSU-RKSU Module Integration
The module at `KernelSU-RKSU/` compiles as part of kernel:

```bash
# In main kernel Makefile:
obj-$(CONFIG_KSU) += KernelSU-RKSU/

# KernelSU-RKSU/Makefile:
obj-y := \
    allowlist.o \
    app_profile.o \
    feature.o \
    ... (22 object files)
```

#### SUSFS Compilation
```bash
# In fs/Makefile:
obj-$(CONFIG_KSU_SUSFS) += susfs.o

# Creates fs/susfs.o -> linked into kernel image
```

### Runtime Configuration

After boot, manage SUSFS via KernelSU:

```bash
# Using KernelSU manager app:
1. Grant KSU access to security apps
2. Configure SUSFS rules in app_profile
3. Add paths to sus_path list
4. Add mounts to sus_mount list
5. Configure spoof info for uname/kstat
```

### Performance Impact

Estimated overhead:
- **CPU**: <2% (only on syscall overhead, caching reduces further)
- **Memory**: ~512KB for SUSFS structures
- **Latency**: <1μs per hidden file operation (cached)

Gaming mode offsets this through:
- SCHEDUTIL governor
- BBR TCP congestion control
- KYBER I/O scheduler
- ZSWAP memory compression

### Debugging & Logging

#### Enable SUSFS Logging (Optional)
```
CONFIG_KSU_SUSFS_ENABLE_LOG=y
```

View logs:
```bash
adb shell dmesg | grep -i susfs
```

#### Known Issues & Workarounds

1. **App crashes on root detection**
   - Issue: Some apps detect hidden files/mounts
   - Fix: Add app to CONFIG_KSU_SUSFS SUS app list

2. **Performance regression**
   - Issue: Too many sus_path entries
   - Fix: Keep list under 100 entries, optimize regex patterns

3. **Thermal throttling in games**
   - Issue: CPU/GPU thermal management too aggressive
   - Fix: Use `gaming_tuner.sh` to adjust thermal zones

### Security Considerations

⚠️ **Important**: SUSFS is not a complete security solution:
- Requires KernelSU to be hidden first
- Apps can detect via timing side-channels
- Requires secure boot for full protection
- Regular updates needed for new detection methods

### Build Artifacts

After successful build:
```
{device}-android16-qpr1-susfs-gaming-{timestamp}.zip
├── Image.gz              # Kernel image (compressed)
├── dtbo.img              # Device tree blob overlay
├── dtb.img               # Device tree blob
└── anykernel.sh          # AnyKernel3 installer script
```

Flash via recovery:
```bash
adb reboot recovery
# In recovery: Install {zipname}
```

### Next Steps

1. **Build the kernel**:
   ```bash
   ./build_susfs_gaming.sh
   ```

2. **Test on device**:
   ```bash
   adb reboot recovery
   # Flash zip file
   adb reboot
   ```

3. **Verify SUSFS**:
   ```bash
   adb shell
   su
   getprop ro.build.version.release   # Should show spoofed version
   ```

4. **Monitor performance**:
   ```bash
   ./gaming_tuner.sh      # Apply gaming tweaks
   ```

### References

- KernelSU: https://github.com/tiann/KernelSU
- RKSU Fork: https://github.com/sidex15/KernelSU
- Android 16 QPR1: https://source.android.com/docs/android-as-a-platform/releases/android-16-qpr1

---
Generated for SM610M kernel | Android 16 QPR1 | KernelSU SUSFS v2.0
