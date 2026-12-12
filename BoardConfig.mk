#
# Copyright (C) 2023 The Android Open Source Project
# Copyright (C) 2023 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/vivo/z8

# For building with minimal manifest
ALLOW_MISSING_DEPENDENCIES := true

# Architecture (MTK Dimensity 8200, code tree mt6895)
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a78

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a55

# Power
ENABLE_CPUSETS := true
ENABLE_SCHEDBOOST := true

# Bootloader
PRODUCT_PLATFORM := mt6895
TARGET_BOOTLOADER_BOARD_NAME := mt6895
TARGET_NO_BOOTLOADER := true

# Platform
TARGET_BOARD_PLATFORM := mt6895
TARGET_BOARD_PLATFORM_GPU := mali-g610

# Kernel (prebuilt from stock boot.img, hdr v4, OS 12.0.0)
BOARD_KERNEL_IMAGE_NAME := Image
BOARD_BOOT_HEADER_VERSION := 4
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_KERNEL_BASE := 0x40000000
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2 cgroup.memory=nokmem

# Kernel - prebuilt
TARGET_FORCE_PREBUILT_KERNEL := true
ifeq ($(TARGET_FORCE_PREBUILT_KERNEL),true)
    TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/kernel
endif

# dtb (from stock vendor_boot) + dtbo (from stock dtbo partition)
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/dtbo.img
TARGET_PREBUILT_DTB := $(DEVICE_PATH)/prebuilt/dtb
BOARD_INCLUDE_DTB_IN_BOOTIMG := true

# Recovery as vendor_boot (iQOO Z8 has NO dedicated recovery partition)
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 134217728
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
BOARD_MOVE_GSI_AVB_KEYS_TO_VENDOR_BOOT := true
BOARD_BOOTIMAGE_PARTITION_SIZE := 100663296
BOARD_DTBOIMG_PARTITION_SIZE := 8388608 # TODO: verify against real GPT

# GKI: required so init_first_stage/linker and kernel modules install into
# vendor ramdisk (without it vendor_boot.img is packed with an EMPTY ramdisk)
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_RAMDISK_USE_LZ4 := true # stock vendor_boot ramdisk is lz4 legacy

# Kernel modules into vendor ramdisk (canonical GKI mechanism; stock top-level
# flat set = 274 .ko incl. wifi modules referenced by init.recovery.wifi.rc)
# NOTE: do NOT set BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD / _RECOVERY_ variant.
# The OrangeFox build system treats those list files as modules, installs them
# into lib/modules/ and writes their basename into the generated modules.load
# (product contained literal "modules.load" -> zero modules loaded at boot).
# Real stock lists are injected verbatim via AndroidBoard.mk instead.
BOARD_VENDOR_RAMDISK_KERNEL_MODULES := $(wildcard $(DEVICE_PATH)/prebuilt/modules/*.ko)

# Load addresses must match stock vendor_boot exactly (bootloader places
# vendor ramdisk/dtb at these physical addresses).
# stock: kernel 0x40000000, ramdisk 0x66f00000, tags 0x47c80000, dtb 0x47c80000
BOARD_KERNEL_BASE       := 0x40000000
BOARD_KERNEL_OFFSET     := 0x00000000
BOARD_RAMDISK_OFFSET    := 0x26f00000
BOARD_TAGS_OFFSET       := 0x07c80000
BOARD_DTB_OFFSET        := 0x07c80000

# A/B
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS += \
    boot \
    dtbo \
    odm \
    odm_dlkm \
    product \
    system \
    system_ext \
    vbmeta \
    vbmeta_system \
    vbmeta_vendor \
    vendor \
    vendor_boot \
    vendor_dlkm

# AVB (disable flags via patched vbmeta on device side)
BOARD_AVB_ENABLE := false

# Partitions (values TODO: verify against on-device GPT; floor = sum of OTA dynamic images ≈ 10.0GB)
BOARD_SUPER_PARTITION_SIZE := 10737418240
BOARD_SUPER_PARTITION_GROUPS := mtk_dynamic_partitions
BOARD_MTK_DYNAMIC_PARTITIONS_SIZE := 10733223936 # super - 4MB, exact
BOARD_MTK_DYNAMIC_PARTITIONS_PARTITION_LIST := system system_ext product vendor vendor_dlkm odm odm_dlkm
BOARD_PARTITION_LIST := $(call to-upper, $(BOARD_MTK_DYNAMIC_PARTITIONS_PARTITION_LIST))
$(foreach p, $(BOARD_PARTITION_LIST), $(eval BOARD_$(p)IMAGE_FILE_SYSTEM_TYPE := erofs))
$(foreach p, $(BOARD_PARTITION_LIST), $(eval TARGET_COPY_OUT_$(p) := $(call to-lower, $(p))))

# System as root
BOARD_BUILD_SYSTEM_ROOT_IMAGE := false
BOARD_ROOT_EXTRA_FOLDERS := metadata cust vgc
BOARD_SUPPRESS_SECURE_ERASE := true

# File systems (stock: erofs dynamic partitions, f2fs data)
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_SYSTEMIMAGE_PARTITION_TYPE := erofs
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_COPY_OUT_VENDOR := vendor

# Recovery
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery/root/fstab.z8
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
RECOVERY_SDCARD_ON_DATA := true

# Crypto (Trustonic Kinibi TEE: decryption NOT possible, skip FBE flow in Fox vars)
TW_INCLUDE_CRYPTO := true
PLATFORM_VERSION := 12
PLATFORM_VERSION_LAST_STABLE := $(PLATFORM_VERSION)
PLATFORM_SECURITY_PATCH := 2099-12-31
VENDOR_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)
BOOT_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)

# Tool
TW_INCLUDE_REPACKTOOLS := true
TW_INCLUDE_RESETPROP := true
TW_INCLUDE_LIBRESETPROP := true
TW_INCLUDE_LPDUMP := true
TW_INCLUDE_LPTOOLS := true

# TWRP Configuration
TW_THEME := portrait_hdpi
ifeq ($(TW_DEVICE_VERSION),)
    TW_DEVICE_VERSION=PD2314
endif
BOARD_HAS_NO_REAL_SDCARD := true
TW_EXCLUDE_DEFAULT_USB_INIT := true
TW_EXTRA_LANGUAGES := true
TW_INCLUDE_NTFS_3G := true
TARGET_USES_MKE2FS := true
TW_USE_TOOLBOX := true
TW_INPUT_BLACKLIST := "hbtp_vm"
TW_BRIGHTNESS_PATH := "/sys/class/leds/lcd-backlight/brightness"
TW_MAX_BRIGHTNESS := 2047 # TODO: verify on device
TW_DEFAULT_BRIGHTNESS := 1024
TW_NO_SCREEN_BLANK := true
TW_EXCLUDE_APEX := true
TW_BATTERY_SYSFS_WAIT_SECONDS := 5

# Debug
TWRP_INCLUDE_LOGCAT := true
TARGET_USES_LOGD := true

# Serialno
TW_USE_SERIALNO_PROPERTY_FOR_DEVICE_ID := true
