include $(THEOS)/makefiles/common.mk

TWEAK_NAME = LiquidGlassBackboardd

LiquidGlassBackboardd_FILES      = $(wildcard *.mm)
LiquidGlassBackboardd_CFLAGS     = -fobjc-arc -std=c++17 -fno-objc-arc-exceptions -Wno-deprecated-declarations -Wno-error
LiquidGlassBackboardd_FRAMEWORKS = Metal QuartzCore CoreFoundation
LiquidGlassBackboardd_LDFLAGS    = -lc++

include $(THEOS_MAKE_PATH)/tweak.mk
