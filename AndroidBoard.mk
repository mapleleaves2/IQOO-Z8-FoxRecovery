LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),z8)

# vendor_boot packaging expects $(PRODUCT_OUT)/dtb.img; provide it from prebuilt dtb
$(PRODUCT_OUT)/dtb.img : $(TARGET_PREBUILT_DTB)
	cp $(TARGET_PREBUILT_DTB) $(PRODUCT_OUT)/dtb.img

# ---------------------------------------------------------------------------
# vendor_ramdisk extras the build system cannot produce correctly:
#  1. stock module loader lists (modules.load / load.recovery / alias / dep /
#     softdep) - the *_LOAD BoardConfig variables are broken in this tree
#     (see BoardConfig.mk note), so we inject the verbatim stock files.
#  2. first_stage_ramdisk - stock normal-boot files (fstab.emmc, fstab.mt6895,
#     snapuserd, e2fsck, linker + libs). Without fstab the stock system fails
#     first stage mount after this recovery replaces vendor_boot.
#
# Anything under $(PRODUCT_OUT)/vendor_ramdisk/ is packed into the vendor_boot
# ramdisk. Two mechanisms are used, deliberately:
#  - first_stage_ramdisk files go through PRODUCT_COPY_FILES. AOSP's
#    base_rules.mk already has generic copy rules for */system/bin/* and
#    */system/lib64/* targets; adding our own explicit rules for those paths
#    collides ("overriding commands ... previously defined at base_rules.mk").
#  - module loader lists are plain data (lib/modules/*) which base_rules does
#    not touch, so they use explicit rules + ALL_DEFAULT_INSTALLED_MODULES.
# ---------------------------------------------------------------------------
VENDOR_RAMDISK_OUT := $(PRODUCT_OUT)/vendor_ramdisk
FSRD := $(VENDOR_RAMDISK_OUT)/first_stage_ramdisk
MODS := $(VENDOR_RAMDISK_OUT)/lib/modules
FS := $(DEVICE_PATH)/prebuilt/first_stage_ramdisk

VRD := vendor_ramdisk/first_stage_ramdisk
PRODUCT_COPY_FILES += \
    $(FS)/fstab.emmc:$(VRD)/fstab.emmc \
    $(FS)/fstab.mt6895:$(VRD)/fstab.mt6895 \
    $(FS)/system/bin/e2fsck:$(VRD)/system/bin/e2fsck \
    $(FS)/system/bin/linker64:$(VRD)/system/bin/linker64 \
    $(FS)/system/bin/linker_asan64:$(VRD)/system/bin/linker_asan64 \
    $(FS)/system/bin/snapuserd:$(VRD)/system/bin/snapuserd \
    $(FS)/system/lib64/ld-android.so:$(VRD)/system/lib64/ld-android.so \
    $(FS)/system/lib64/libbase.so:$(VRD)/system/lib64/libbase.so \
    $(FS)/system/lib64/libc++.so:$(VRD)/system/lib64/libc++.so \
    $(FS)/system/lib64/libc.so:$(VRD)/system/lib64/libc.so \
    $(FS)/system/lib64/libdl.so:$(VRD)/system/lib64/libdl.so \
    $(FS)/system/lib64/libext2_blkid.so:$(VRD)/system/lib64/libext2_blkid.so \
    $(FS)/system/lib64/libext2_com_err.so:$(VRD)/system/lib64/libext2_com_err.so \
    $(FS)/system/lib64/libext2_e2p.so:$(VRD)/system/lib64/libext2_e2p.so \
    $(FS)/system/lib64/libext2_quota.so:$(VRD)/system/lib64/libext2_quota.so \
    $(FS)/system/lib64/libext2_uuid.so:$(VRD)/system/lib64/libext2_uuid.so \
    $(FS)/system/lib64/libext2fs.so:$(VRD)/system/lib64/libext2fs.so \
    $(FS)/system/lib64/liblog.so:$(VRD)/system/lib64/liblog.so \
    $(FS)/system/lib64/libm.so:$(VRD)/system/lib64/libm.so \
    $(FS)/system/lib64/libsparse.so:$(VRD)/system/lib64/libsparse.so \
    $(FS)/system/lib64/libz.so:$(VRD)/system/lib64/libz.so

# Module loader lists: plain data, no base_rules collision.
VENDOR_RAMDISK_EXTRA_FILES := \
    $(MODS)/modules.load \
    $(MODS)/modules.load.recovery \
    $(MODS)/modules.alias \
    $(MODS)/modules.dep \
    $(MODS)/modules.softdep

$(MODS)/modules.load: $(DEVICE_PATH)/prebuilt/modules/modules.load
	$(copy-file-to-target)
$(MODS)/modules.load.recovery: $(DEVICE_PATH)/prebuilt/modules/modules.load.recovery
	$(copy-file-to-target)
$(MODS)/modules.alias: $(DEVICE_PATH)/prebuilt/modules/modules.alias
	$(copy-file-to-target)
$(MODS)/modules.dep: $(DEVICE_PATH)/prebuilt/modules/modules.dep
	$(copy-file-to-target)
$(MODS)/modules.softdep: $(DEVICE_PATH)/prebuilt/modules/modules.softdep
	$(copy-file-to-target)

ALL_DEFAULT_INSTALLED_MODULES += $(VENDOR_RAMDISK_EXTRA_FILES)

endif
