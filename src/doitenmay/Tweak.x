#import <UIKit/UIKit.h>

extern CFTypeRef MGCopyAnswer(CFStringRef key);

%hookf(CFTypeRef, MGCopyAnswer, CFStringRef key) {
    if (key) {
        NSString *k = (__bridge NSString *)key;
        if ([k isEqualToString:@"marketing-name"] ||
            [k isEqualToString:@"Z/dqyWS6OZTRy10UcmUAhw"] ||
            [k isEqualToString:@"marketing-product-name"] ||
            [k isEqualToString:@"Kh53qh9fRc5mAILgFmVXZA"]) {
            return CFSTR("iPhone 16 Pro Max");
        }
    }
    return %orig;
}

static NSString *const kOld = @"iPhone 8";
static NSString *const kNew = @"iPhone 16 Pro Max";

%hook UILabel
- (void)setText:(NSString *)text {
    if ([text isEqualToString:kOld]) text = kNew;
    %orig(text);
}

- (void)setAttributedText:(NSAttributedString *)text {
    if ([text.string isEqualToString:kOld]) {
        NSMutableAttributedString *m = [text mutableCopy];
        [m.mutableString setString:kNew];
        text = m;
    }
    %orig(text);
}
%end
