TARGET := iphone:clang:10.3:6.0
ARCHS = armv7

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = DeviceInfoPrefs
DeviceInfoPrefs_FILES = DIRootListController.m
DeviceInfoPrefs_FRAMEWORKS = UIKit
DeviceInfoPrefs_PRIVATE_FRAMEWORKS = Preferences
DeviceInfoPrefs_INSTALL_PATH = /Library/PreferenceBundles
DeviceInfoPrefs_CFLAGS = -fobjc-arc -fno-modules -Wno-deprecated-module-dot-map

include $(THEOS_MAKE_PATH)/bundle.mk
