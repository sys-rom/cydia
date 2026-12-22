TARGET := iphone:clang:latest:14.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME ?= rootless

include $(THEOS)/makefiles/common.mk
SUBPROJECTS += devinfoprefs
include $(THEOS_MAKE_PATH)/aggregate.mk
