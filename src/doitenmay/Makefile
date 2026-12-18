TARGET := iphone:clang:16.5:15.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = Preferences
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = DoiTenMay
DoiTenMay_FILES = Tweak.x
DoiTenMay_CFLAGS = -fobjc-arc
DoiTenMay_FRAMEWORKS = UIKit
DoiTenMay_LIBRARIES = MobileGestalt
include $(THEOS_MAKE_PATH)/tweak.mk
