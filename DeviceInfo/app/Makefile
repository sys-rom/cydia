TARGET := iphone:clang:10.3:6.0
ARCHS = armv7

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = iPhoneDatabase
iPhoneDatabase_FILES = main.m
iPhoneDatabase_FRAMEWORKS = UIKit CoreGraphics
iPhoneDatabase_CFLAGS = -fobjc-arc -fno-modules -Wno-deprecated-module-dot-map -I../devinfoprefs
# New ld misreads the old SDK stub for armv7; resolve this symbol from libobjc at runtime
iPhoneDatabase_LDFLAGS = -Wl,-U,_objc_msgSend_stret

include $(THEOS_MAKE_PATH)/application.mk
