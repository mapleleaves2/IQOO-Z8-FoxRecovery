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

# Kernel modules are installed via BOARD_VENDOR_RAMDISK_KERNEL_MODULES
# (BoardConfig.mk) — the canonical GKI mechanism. ELF files must NOT go
# through PRODUCT_COPY_FILES (AOSP rejects them there).

# Non-ELF recovery root additions (stock rc files + touch firmware) must be
# copied explicitly — nothing in the tree does it automatically.
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,${LOCAL_PATH}/recovery/root,${TARGET_COPY_OUT_RECOVERY}/root)
