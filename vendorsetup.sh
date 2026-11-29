#
# Copyright (C) 2023 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

# 关于橙狐变量详见 fox_12.1/vendor/recovery/orangefox_build_vars.txt
export TW_DEFAULT_LANGUAGE="zh_CN"
export LC_ALL="C"
export ALLOW_MISSING_DEPENDENCIES=true

echo -e "\x1b[96mz8: 开始添加OrangeFox Vars...\x1b[m"

## 构建信息
export OF_MAINTAINER=MapleLeaf
export FOX_MAINTAINER_PATCH_VERSION=$(date +%y%m%d)

## 添加功能
export FOX_REPLACE_TOOLBOX_GETPROP=1
export FOX_USE_TAR_BINARY=1
export FOX_USE_LZ4_BINARY=1
export FOX_USE_ZSTD_BINARY=1
export FOX_USE_DATE_BINARY=1
export FOX_USE_BASH_SHELL=1
export FOX_ASH_IS_BASH=1
export FOX_ENABLE_APP_MANAGER=1
export FOX_USE_GREP_BINARY=1
export FOX_USE_XZ_UTILS=1
export OF_ENABLE_LPTOOLS=1

## 添加橙狐特殊处理
# Z8 无独立 recovery 分区（recovery 在 vendor_boot），勿设 OF_AB_DEVICE_WITH_RECOVERY_PARTITION
export FOX_RECOVERY_SYSTEM_PARTITION="/dev/block/mapper/system"
export FOX_RECOVERY_VENDOR_PARTITION="/dev/block/mapper/vendor"
# vendor_boot ramdisk 为 lz4_legacy 压缩（已实测确认）
export OF_USE_LZ4_COMPRESSION=1
# TEE = Trustonic Kinibi，recovery 内无法解密，跳过 FBE 解密流程防止卡 logo
export OF_SKIP_FBE_DECRYPTION=1
export OF_NO_RELOAD_AFTER_DECRYPTION=1
export OF_NO_TREBLE_COMPATIBILITY_CHECK=1
export FOX_RESET_SETTINGS=disabled
export FOX_DELETE_AROMAFM=1

## 硬件功能设定
export OF_USE_GREEN_LED=0

## 界面显示设定 (iQOO Z8: 2400x1080, 居中挖孔)
export OF_SCREEN_H=2400
export OF_STATUS_H=100
export OF_STATUS_INDENT_LEFT=0
export OF_STATUS_INDENT_RIGHT=0
export OF_HIDE_NOTCH=1
export OF_CLOCK_POS=1
export OF_ALLOW_DISABLE_NAVBAR=0

## 刷机脚本兼容
export FOX_BUGGED_AOSP_ARB_WORKAROUND="1546300800";
export OF_QUICK_BACKUP_LIST="/boot;/vendor_boot;/data;"
export OF_IGNORE_LOGICAL_MOUNT_ERRORS=1
export OF_UNBIND_SDCARD_F2FS=1
export OF_DEFAULT_TIMEZONE="TAIST-8;TAIDT"
export OF_SUPPORT_VBMETA_AVB2_PATCHING=1
export FOX_ALLOW_EARLY_SETTINGS_LOAD=1
export OF_OPTIONS_LIST_NUM=11
export OF_FORCE_USE_RECOVERY_FSTAB=1
export OF_DEFAULT_KEYMASTER_VERSION=4.1

## Root 管理器支持
export FOX_ENABLE_KERNELSU_SUPPORT=1
export FOX_ENABLE_KERNELSU_NEXT_SUPPORT=1
export FOX_ENABLE_SUKISU_SUPPORT=1

## super 分区大小（VAB 设备专用变量）
export OF_DYNAMIC_FULL_SIZE=10737418240

# 使用新版 magiskboot + 修补 vbmeta 头禁用 avb 验证
export FOX_USE_UPDATED_MAGISKBOOT=1
export FOX_PATCH_VBMETA_FLAG=1

F=$(find "device" -maxdepth 3 -type d -name "z8" | head -1)
# 修改启动画面背景色为#000000
mkdir -p "$F"/recovery/root/twres
\cp -fp bootable/recovery/gui/theme/portrait_hdpi/splash.xml "$F"/recovery/root/twres/splash.xml
sed -i 's/value="#D34E38"/value="#000000"/g' "$F"/recovery/root/twres/splash.xml
sed -i 's/value="#FF8038"/value="#000000"/g' "$F"/recovery/root/twres/splash.xml

echo -e "\x1b[96mz8: 当你看到这个消息的时候，所有的OrangeFox Var已经添加完毕！\x1b[m"
