// Reminders in the notification centre. Only for an app in a bundle: macOS ends any other one that asks.
#import <AppKit/AppKit.h>
#import <UserNotifications/UserNotifications.h>
#include "mac.h"

@interface ChillNotices : NSObject <UNUserNotificationCenterDelegate>
@end
@implementation ChillNotices
- (void)userNotificationCenter:(UNUserNotificationCenter *)center willPresentNotification:(UNNotification *)notification
         withCompletionHandler:(void (^)(UNNotificationPresentationOptions))done {
    (void)center; (void)notification;
    done(UNNotificationPresentationOptionBanner | UNNotificationPresentationOptionList | UNNotificationPresentationOptionSound);
}
- (void)userNotificationCenter:(UNUserNotificationCenter *)center didReceiveNotificationResponse:(UNNotificationResponse *)response
         withCompletionHandler:(void (^)(void))done {
    (void)center;
    uint64_t item = strtoull(response.notification.request.identifier.UTF8String, NULL, 10);
    if ([response.actionIdentifier isEqual:@"done"]) chill_mac_tell(CHILL_DONE, item);
    if ([response.actionIdentifier isEqual:UNNotificationDefaultActionIdentifier]) chill_mac_tell(CHILL_OPEN, item);
    done();
}
@end

static ChillNotices *g_notices;

// Call once, before the app starts to run, or macOS drops the click that started it.
bool chill_mac_notices_start(void) {
    g_notices = [ChillNotices new];
    UNUserNotificationCenter *center = UNUserNotificationCenter.currentNotificationCenter;
    center.delegate = g_notices;
    UNNotificationAction *done = [UNNotificationAction actionWithIdentifier:@"done" title:@"Done" options:0];
    [center setNotificationCategories:[NSSet setWithObject:[UNNotificationCategory categoryWithIdentifier:@"item"
        actions:@[ done ] intentIdentifiers:@[] options:0]]];
    return true;
}

// 0 if you never said, 1 if you allowed it, 2 if not. Not for the main thread: macOS takes a moment to answer.
uint32_t chill_mac_notices_permission(void) {
    __block uint32_t said = 0;
    dispatch_semaphore_t answered = dispatch_semaphore_create(0);
    [UNUserNotificationCenter.currentNotificationCenter getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings *settings) {
        said = settings.authorizationStatus == UNAuthorizationStatusNotDetermined ? 0 : settings.authorizationStatus == UNAuthorizationStatusDenied ? 2 : 1;
        dispatch_semaphore_signal(answered);
    }];
    dispatch_semaphore_wait(answered, dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC));
    return said;
}

// Shows macOS's own question. Once while the app runs, since it stays there until you answer.
void chill_mac_notices_ask(void) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        [UNUserNotificationCenter.currentNotificationCenter requestAuthorizationWithOptions:UNAuthorizationOptionAlert | UNAuthorizationOptionSound
            completionHandler:^(BOOL granted, NSError *error) { (void)granted; (void)error; }];
    });
}

void chill_mac_notices_show(uint64_t item, const uint8_t *text, size_t length) {
    UNMutableNotificationContent *content = [UNMutableNotificationContent new];
    content.title = [[NSString alloc] initWithBytes:text length:length encoding:NSUTF8StringEncoding] ?: @"";
    content.categoryIdentifier = @"item";
    content.sound = UNNotificationSound.defaultSound;
    NSString *name = [NSString stringWithFormat:@"%llu", item];
    [UNUserNotificationCenter.currentNotificationCenter
        addNotificationRequest:[UNNotificationRequest requestWithIdentifier:name content:content trigger:nil] withCompletionHandler:nil];
}

// Takes away every reminder but those of `items`.
void chill_mac_notices_keep(const uint64_t *items, size_t count) {
    NSMutableSet<NSString *> *kept = [NSMutableSet set];
    for (size_t i = 0; i < count; i++) [kept addObject:[NSString stringWithFormat:@"%llu", items[i]]];
    UNUserNotificationCenter *center = UNUserNotificationCenter.currentNotificationCenter;
    [center getDeliveredNotificationsWithCompletionHandler:^(NSArray<UNNotification *> *delivered) {
        NSMutableArray<NSString *> *gone = [NSMutableArray array];
        for (UNNotification *each in delivered)
            if (![kept containsObject:each.request.identifier]) [gone addObject:each.request.identifier];
        if (gone.count > 0) [center removeDeliveredNotificationsWithIdentifiers:gone];
    }];
}
