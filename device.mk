#
# Copyright (C) 2023 The Android Open Source Project
# Copyright (C) 2023 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/vivo/z8

# Dynamic Partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Fastbootd
TW_INCLUDE_FASTBOOTD := true

# API
PRODUCT_TARGET_VNDK_VERSION := 32
PRODUCT_SHIPPING_API_LEVEL := 31

# A/B
ENABLE_VIRTUAL_AB := true

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# Kernel modules (5.10-gki, from stock vendor_boot recovery ramdisk) live in
# recovery/root/lib/modules/ and are auto-packed into the recovery ramdisk
# (they must NOT go through PRODUCT_COPY_FILES: AOSP rejects ELF files there).
# With BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT they land in vendor_boot.
# Loaded at boot by kernel_module_loader (ymdzq patch: load prebuilt modules first)

# Stock recovery ramdisk init rc files are placed in recovery/root/ (auto-packed)
# fstab: TARGET_RECOVERY_FSTAB set in BoardConfig
