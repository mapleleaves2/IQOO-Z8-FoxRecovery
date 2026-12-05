LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),z8)

# vendor_boot packaging expects $(PRODUCT_OUT)/dtb.img; provide it from prebuilt dtb
$(PRODUCT_OUT)/dtb.img : $(TARGET_PREBUILT_DTB)
	cp $(TARGET_PREBUILT_DTB) $(PRODUCT_OUT)/dtb.img

# Stock first_stage_ramdisk files (fstab, linker, libs, e2fsck, snapuserd) and
# the verbatim module loader lists (modules.load / alias / dep / softdep) are
# injected into the finished vendor_boot cpio by scripts/inject_fsr.py, driven
# from the cloud-build workflow after mka.
#
# They deliberately do NOT go through make rules here:
#   - PRODUCT_COPY_FILES rejects ELF under */bin, */lib, */lib64
#     (AOSP 12 core/Makefile:74-77 -> copy-non-elf-file-checked -> error)
#   - explicit copy rules for those paths collide with base_rules.mk:524
#     ("overriding commands ... previously defined at base_rules.mk")
#   - '%' pattern rules are rejected by kati ("implicit rules are obsolete")
# The post-build cpio path is the same one validated on-device via stockfix18.

endif
