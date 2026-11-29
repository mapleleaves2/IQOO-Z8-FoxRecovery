LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),z8)

# vendor_boot packaging expects $(PRODUCT_OUT)/dtb.img; provide it from prebuilt dtb
$(PRODUCT_OUT)/dtb.img : $(TARGET_PREBUILT_DTB)
	cp $(TARGET_PREBUILT_DTB) $(PRODUCT_OUT)/dtb.img

endif
