# Liquid Glass cho iPhone 8, iOS 16 (arm64). Build: bash build.sh (cần THEOS).
export TARGET := iphone:clang:16.5:16.0
export ARCHS := arm64
THEOS_PACKAGE_SCHEME ?= rootless
INSTALL_TARGET_PROCESSES = backboardd SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = LiquidGlass

LiquidGlass_FILES      = Tweak.x $(wildcard Hooks/*.x) $(wildcard Shared/*.[xm])
LiquidGlass_CFLAGS     = -fobjc-arc -Wno-deprecated-declarations -Wno-error
LiquidGlass_FRAMEWORKS = UIKit QuartzCore CoreText CoreGraphics CoreMotion

include $(THEOS_MAKE_PATH)/tweak.mk
SUBPROJECTS += LiquidAssBackboardd
include $(THEOS_MAKE_PATH)/aggregate.mk

after-stage::
	mkdir -p $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences
	cp Prefs.plist $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences/LiquidGlass.plist
	mkdir -p $(THEOS_STAGING_DIR)/Library/LiquidGlass
	cp Resources/SFAdaptiveSoftNumeric-VF.otf $(THEOS_STAGING_DIR)/Library/LiquidGlass/
