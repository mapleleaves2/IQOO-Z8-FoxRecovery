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
# Anything under $(PRODUCT_OUT)/vendor_ramdisk/ that is listed in
# ALL_DEFAULT_INSTALLED_MODULES is packed into the vendor_boot ramdisk.
# ---------------------------------------------------------------------------
VENDOR_RAMDISK_OUT := $(PRODUCT_OUT)/vendor_ramdisk
FSRD := $(VENDOR_RAMDISK_OUT)/first_stage_ramdisk
MODS := $(VENDOR_RAMDISK_OUT)/lib/modules
FS := $(DEVICE_PATH)/prebuilt/first_stage_ramdisk

VENDOR_RAMDISK_EXTRA_FILES := \
    $(MODS)/modules.load \
    $(MODS)/modules.load.recovery \
    $(MODS)/modules.alias \
    $(MODS)/modules.dep \
    $(MODS)/modules.softdep \
    $(FSRD)/fstab.mt6895 \
    $(FSRD)/fstab.emmc \
    $(FSRD)/system/bin/e2fsck \
    $(FSRD)/system/bin/linker64 \
    $(FSRD)/system/bin/linker_asan64 \
    $(FSRD)/system/bin/snapuserd \
    $(FSRD)/system/lib64/ld-android.so \
    $(FSRD)/system/lib64/libbase.so \
    $(FSRD)/system/lib64/libc++.so \
    $(FSRD)/system/lib64/libc.so \
    $(FSRD)/system/lib64/libdl.so \
    $(FSRD)/system/lib64/libext2_blkid.so \
    $(FSRD)/system/lib64/libext2_com_err.so \
    $(FSRD)/system/lib64/libext2_e2p.so \
    $(FSRD)/system/lib64/libext2_quota.so \
    $(FSRD)/system/lib64/libext2_uuid.so \
    $(FSRD)/system/lib64/libext2fs.so \
    $(FSRD)/system/lib64/liblog.so \
    $(FSRD)/system/lib64/libm.so \
    $(FSRD)/system/lib64/libsparse.so \
    $(FSRD)/system/lib64/libz.so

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

$(FSRD)/fstab.mt6895: $(FS)/fstab.mt6895
	$(copy-file-to-target)
$(FSRD)/fstab.emmc: $(FS)/fstab.emmc
	$(copy-file-to-target)

# Explicit rules only: kati rejects pattern rules ("implicit rules are
# obsolete"). Keep one rule per file, matching VENDOR_RAMDISK_EXTRA_FILES.
$(FSRD)/system/bin/e2fsck: $(FS)/system/bin/e2fsck | $(FSRD)/system/bin
	$(copy-file-to-target)
$(FSRD)/system/bin/linker64: $(FS)/system/bin/linker64 | $(FSRD)/system/bin
	$(copy-file-to-target)
$(FSRD)/system/bin/linker_asan64: $(FS)/system/bin/linker_asan64 | $(FSRD)/system/bin
	$(copy-file-to-target)
$(FSRD)/system/bin/snapuserd: $(FS)/system/bin/snapuserd | $(FSRD)/system/bin
	$(copy-file-to-target)

$(FSRD)/system/lib64/ld-android.so: $(FS)/system/lib64/ld-android.so | $(FSRD)/system/lib64
	$(copy-file-to-target)
$(FSRD)/system/lib64/libbase.so: $(FS)/system/lib64/libbase.so | $(FSRD)/system/lib64
	$(copy-file-to-target)
$(FSRD)/system/lib64/libc++.so: $(FS)/system/lib64/libc++.so | $(FSRD)/system/lib64
	$(copy-file-to-target)
$(FSRD)/system/lib64/libc.so: $(FS)/system/lib64/libc.so | $(FSRD)/system/lib64
	$(copy-file-to-target)
$(FSRD)/system/lib64/libdl.so: $(FS)/system/lib64/libdl.so | $(FSRD)/system/lib64
	$(copy-file-to-target)
$(FSRD)/system/lib64/libext2_blkid.so: $(FS)/system/lib64/libext2_blkid.so | $(FSRD)/system/lib64
	$(copy-file-to-target)
$(FSRD)/system/lib64/libext2_com_err.so: $(FS)/system/lib64/libext2_com_err.so | $(FSRD)/system/lib64
	$(copy-file-to-target)
$(FSRD)/system/lib64/libext2_e2p.so: $(FS)/system/lib64/libext2_e2p.so | $(FSRD)/system/lib64
	$(copy-file-to-target)
$(FSRD)/system/lib64/libext2_quota.so: $(FS)/system/lib64/libext2_quota.so | $(FSRD)/system/lib64
	$(copy-file-to-target)
$(FSRD)/system/lib64/libext2_uuid.so: $(FS)/system/lib64/libext2_uuid.so | $(FSRD)/system/lib64
	$(copy-file-to-target)
$(FSRD)/system/lib64/libext2fs.so: $(FS)/system/lib64/libext2fs.so | $(FSRD)/system/lib64
	$(copy-file-to-target)
$(FSRD)/system/lib64/liblog.so: $(FS)/system/lib64/liblog.so | $(FSRD)/system/lib64
	$(copy-file-to-target)
$(FSRD)/system/lib64/libm.so: $(FS)/system/lib64/libm.so | $(FSRD)/system/lib64
	$(copy-file-to-target)
$(FSRD)/system/lib64/libsparse.so: $(FS)/system/lib64/libsparse.so | $(FSRD)/system/lib64
	$(copy-file-to-target)
$(FSRD)/system/lib64/libz.so: $(FS)/system/lib64/libz.so | $(FSRD)/system/lib64
	$(copy-file-to-target)

$(FSRD)/system/bin $(FSRD)/system/lib64:
	mkdir -p $@

ALL_DEFAULT_INSTALLED_MODULES += $(VENDOR_RAMDISK_EXTRA_FILES)

endif
