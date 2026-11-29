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

# Kernel modules (5.10-gki, from stock vendor_boot recovery ramdisk)
# loaded at boot by kernel_module_loader (ymdzq patch: load prebuilt modules first)
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,${LOCAL_PATH}/prebuilt/modules,${TARGET_COPY_OUT_VENDOR_RAMDISK}/lib/modules) \
    $(LOCAL_PATH)/prebuilt/modules.load.recovery:${TARGET_COPY_OUT_VENDOR_RAMDISK}/lib/modules/modules.load.recovery \
    $(call find-copy-subdir-files,*,${LOCAL_PATH}/prebuilt/modules,${TARGET_COPY_OUT_RECOVERY}/root/lib/modules) \
    $(LOCAL_PATH)/prebuilt/modules.load.recovery:${TARGET_COPY_OUT_RECOVERY}/root/lib/modules/modules.load.recovery

# Stock recovery ramdisk init rc files are placed in recovery/root/ (auto-packed)
# fstab: TARGET_RECOVERY_FSTAB set in BoardConfig
