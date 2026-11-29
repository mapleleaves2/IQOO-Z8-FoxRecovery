LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),z8)
    include $(call all-makefiles-under,$(LOCAL_PATH))
endif
