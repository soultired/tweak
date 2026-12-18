// Phần chạy trong SpringBoard: nhận lệnh respring và báo khi backboardd bị lỗi liên tục (chế độ an toàn).
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <dlfcn.h>
#import <signal.h>
#import <unistd.h>
#import "Shared/LGSharedSupport.h"

extern int proc_listpids(uint32_t type, uint32_t typeinfo, void *buffer, int buffersize);
extern int proc_name(int pid, void *buffer, uint32_t buffersize);

typedef NS_OPTIONS(NSUInteger, SBSRelaunchActionOptions) {
    SBSRelaunchActionOptionsRestartRenderServer   = 1 << 0,
    SBSRelaunchActionOptionsFadeToBlackTransition = 1 << 2,
};

@interface SBSRelaunchAction : NSObject
+ (instancetype)actionWithReason:(NSString *)reason options:(SBSRelaunchActionOptions)options targetURL:(NSURL *)targetURL;
@end

@interface FBSSystemService : NSObject
+ (instancetype)sharedService;
- (void)sendActions:(NSSet *)actions withResult:(id)result;
@end

static NSString * const kLGRespringNote = @"aleoo.liquidglass/Respring";
static NSString * const kLGSafeModeNote = @"aleoo.liquidglass/BackboarddSafeMode";
static const char *kLGSafeModePendingPath = "/var/mobile/Library/Accessibility/liquidass-backboardd-alert";
static UIWindow *sLGSafeModeAlertWindow = nil;

static void LG_requestRespring(void) {
    static const char * const processNames[] = {
        "chronod", "WidgetRenderer_Default", "WidgetRenderer_CarPlay", "backboardd", NULL,
    };

    int pidBufferSize = proc_listpids(1 /* PROC_ALL_PIDS */, 0, NULL, 0);
    if (pidBufferSize > 0) {
        NSMutableData *pidData = [NSMutableData dataWithLength:(NSUInteger)pidBufferSize];
        int bytesReturned = proc_listpids(1, 0, pidData.mutableBytes, (int)pidData.length);
        if (bytesReturned > 0) {
            pid_t *pids = (pid_t *)pidData.bytes;
            int pidCount = bytesReturned / (int)sizeof(pid_t);
            for (int i = 0; i < pidCount; i++) {
                pid_t pid = pids[i];
                if (pid <= 0 || pid == getpid()) continue;
                char processName[4096] = {0};
                if (proc_name(pid, processName, sizeof(processName)) <= 0) continue;
                for (NSUInteger n = 0; processNames[n]; n++) {
                    if (strcmp(processName, processNames[n]) != 0) continue;
                    if (kill(pid, SIGTERM) != 0)
                        LGLog(@"respring: không dừng được %s pid %d errno %d", processName, pid, errno);
                    break;
                }
            }
        }
    }

    dlopen("/System/Library/PrivateFrameworks/FrontBoardServices.framework/FrontBoardServices", RTLD_NOW);
    dlopen("/System/Library/PrivateFrameworks/SpringBoardServices.framework/SpringBoardServices", RTLD_NOW);
    Class actionClass = objc_getClass("SBSRelaunchAction");
    Class serviceClass = objc_getClass("FBSSystemService");
    if (!actionClass || !serviceClass) return;
    SBSRelaunchAction *restart = [actionClass
        actionWithReason:@"LiquidGlass"
                 options:(SBSRelaunchActionOptionsRestartRenderServer |
                          SBSRelaunchActionOptionsFadeToBlackTransition)
               targetURL:nil];
    if (restart)
        [[serviceClass sharedService] sendActions:[NSSet setWithObject:restart] withResult:nil];
}

static void LG_respringRequested(CFNotificationCenterRef center, void *observer,
                                 CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    dispatch_async(dispatch_get_main_queue(), ^{ LG_requestRespring(); });
}

static UIViewController *LG_topPresentedController(UIViewController *controller) {
    while (controller.presentedViewController) controller = controller.presentedViewController;
    return controller;
}

static void LG_showSafeModeAlertIfNeeded(void) {
    BOOL pending = access(kLGSafeModePendingPath, F_OK) == 0;
    if ((!pending && !LGBackboardSafeModeActive()) || sLGSafeModeAlertWindow) return;

    UIWindow *window = nil;
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class] ||
            scene.activationState != UISceneActivationStateForegroundActive) continue;
        UIWindow *keyWindow = nil;
        for (UIWindow *candidate in ((UIWindowScene *)scene).windows) {
            if (candidate.hidden || candidate.alpha <= 0.0 || !candidate.rootViewController) continue;
            if (candidate.isKeyWindow) keyWindow = candidate;
            if ([NSStringFromClass(candidate.class) containsString:@"SBCoverSheetWindow"]) {
                window = candidate;
                break;
            }
        }
        if (!window) window = keyWindow;
        if (window) break;
    }
    if (!window) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 500 * NSEC_PER_MSEC),
                       dispatch_get_main_queue(), ^{ LG_showSafeModeAlertIfNeeded(); });
        return;
    }
    sLGSafeModeAlertWindow = window;
    UIViewController *root = LG_topPresentedController(window.rootViewController);

    UIAlertController *alert = [UIAlertController
        alertControllerWithTitle:@"Liquid Glass: chế độ an toàn"
                         message:@"Liquid Glass phát hiện backboardd bị lỗi liên tục nên đã tắt phần lõi để máy khởi động được. Bấm \"Thoát chế độ an toàn\" để thử bật lại, hoặc gỡ gói nếu lỗi vẫn lặp lại."
                  preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault
                                            handler:^(__unused UIAlertAction *a) { sLGSafeModeAlertWindow = nil; }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Thoát chế độ an toàn"
                                              style:UIAlertActionStyleDestructive
                                            handler:^(__unused UIAlertAction *a) {
        LGClearBackboardSafeMode();
        sLGSafeModeAlertWindow = nil;
        LG_requestRespring();
    }]];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 300 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        if (!root.view.window || sLGSafeModeAlertWindow != window) { sLGSafeModeAlertWindow = nil; return; }
        [root presentViewController:alert animated:YES completion:^{ unlink(kLGSafeModePendingPath); }];
    });
}

static void LG_safeModeTriggered(CFNotificationCenterRef center, void *observer,
                                 CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    dispatch_async(dispatch_get_main_queue(), ^{ LG_showSafeModeAlertIfNeeded(); });
}

%ctor {
    if (!LGIsSpringBoardProcess()) return;
    CFNotificationCenterRef center = CFNotificationCenterGetDarwinNotifyCenter();
    CFNotificationCenterAddObserver(center, NULL, LG_respringRequested, (__bridge CFStringRef)kLGRespringNote,
                                    NULL, CFNotificationSuspensionBehaviorCoalesce);
    CFNotificationCenterAddObserver(center, NULL, LG_safeModeTriggered, (__bridge CFStringRef)kLGSafeModeNote,
                                    NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        LG_showSafeModeAlertIfNeeded();
    });
}
