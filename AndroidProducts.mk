#
# Copyright (C) 2023 The Android Open Source Project
# Copyright (C) 2023 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/twrp_z8.mk

COMMON_LUNCH_CHOICES := \
    twrp_z8-user \
    twrp_z8-userdebug \
    twrp_z8-eng
