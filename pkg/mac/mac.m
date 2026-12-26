// The icon in the menu bar, how its panel and the quick window look and where they go, links, and light or dark.
#import <AppKit/AppKit.h>
#import <ServiceManagement/ServiceManagement.h>
#include <fcntl.h>
#include <objc/runtime.h>
#include <unistd.h>
#include "mac.h"

static int g_pipe[2] = {-1, -1};
static NSMutableArray<NSArray<NSNumber *> *> *g_events;
static NSStatusItem *g_icon;

void chill_mac_wake(void) {
    if (g_pipe[1] >= 0) (void)!write(g_pipe[1], "w", 1);
}

void chill_mac_tell(uint32_t what, uint64_t item) {
    @synchronized(NSApp) { [g_events addObject:@[ @(what), @(item) ]]; }
    chill_mac_wake();
}

// The oldest event that nobody has taken yet. False if there is none, and then the pipe is empty too.
bool chill_mac_next(uint32_t *what, uint64_t *item) {
    @synchronized(NSApp) {
        if (g_events.count > 0) {
            *what = g_events[0][0].unsignedIntValue;
            *item = g_events[0][1].unsignedLongLongValue;
            [g_events removeObjectAtIndex:0];
            return true;
        }
    }
    char bytes[64];
    while (read(g_pipe[0], bytes, sizeof bytes) > 0) {}
    return false;
}

@interface ChillWatcher : NSObject
@end
@implementation ChillWatcher
- (void)changed:(NSNotification *)note {
    (void)note;
    chill_mac_wake();
}
- (void)observeValueForKeyPath:(NSString *)path ofObject:(id)object change:(NSDictionary *)change context:(void *)context {
    (void)path; (void)object; (void)change; (void)context;
    chill_mac_wake();
}
- (void)pressed:(id)sender {
    (void)sender;
    chill_mac_tell(CHILL_ICON, 0);
}
// chill://add. Anything else is ignored: any web page can open such a link.
- (void)link:(NSAppleEventDescriptor *)event reply:(NSAppleEventDescriptor *)reply {
    (void)reply;
    NSURL *url = [NSURL URLWithString:[event paramDescriptorForKeyword:keyDirectObject].stringValue ?: @""];
    if ([url.host isEqual:@"add"]) chill_mac_tell(CHILL_ADD, 0);
}
// Opened again while it runs, from Spotlight or the Dock.
- (void)reopen:(NSAppleEventDescriptor *)event reply:(NSAppleEventDescriptor *)reply {
    (void)event; (void)reply;
    chill_mac_tell(CHILL_REOPEN, 0);
}
// Opened by you, and not at login, by a link or by a click on a reminder. Those don't want the window.
- (void)launched:(NSNotification *)note {
    NSAppleEventDescriptor *event = NSAppleEventManager.sharedAppleEventManager.currentAppleEvent;
    bool at_login = event.eventID == kAEOpenApplication
        && [event paramDescriptorForKeyword:keyAEPropData].enumCodeValue == keyAELaunchedAsLogInItem;
    NSNumber *is_plain = note.userInfo[NSApplicationLaunchIsDefaultLaunchKey];
    if (!at_login && (!is_plain || is_plain.boolValue) && !note.userInfo[NSApplicationLaunchUserNotificationKey]) chill_mac_tell(CHILL_REOPEN, 0);
}
- (void)quit:(id)sender {
    (void)sender;
    chill_mac_tell(CHILL_QUIT, 0);
}
// From the Dock, or because the Mac shuts down, restarts or logs you out. Only then does it come with a reason.
- (void)quit:(NSAppleEventDescriptor *)event reply:(NSAppleEventDescriptor *)reply {
    (void)reply;
    // Apple's header calls it a parameter, but senders set it as an attribute. Missing it would keep the Mac from shutting down.
    bool reason = [event attributeDescriptorForKeyword:kAEQuitReason] || [event paramDescriptorForKeyword:kAEQuitReason];
    chill_mac_tell(reason ? CHILL_SHUTDOWN : CHILL_QUIT, 0);
}
@end

static ChillWatcher *g_watcher;

// pkg/ui names a chord by what the current layout types, so Cmd+N does nothing on a Ukrainian one. It asks through this method
// only, so answer with what is at that place on a US keyboard, unless the layout has a Latin letter there.
static const char us[] = "`1234567890-=qwertyuiop[]\\asdfghjkl;'zxcvbnm,./";
static const uint8_t codes[] = {50, 18, 19, 20, 21, 23, 22, 26, 28, 25, 29, 27, 24, 12, 13, 14, 15, 17, 16, 32, 34, 31, 35, 33,
                                30, 42, 0, 1, 2, 3, 5, 4, 38, 40, 37, 41, 39, 6, 7, 8, 9, 11, 45, 46, 43, 47, 44};
_Static_assert(sizeof codes == 47 && sizeof us == 48, "one code for every key");
static NSString *(*g_applying)(id, SEL, NSEventModifierFlags);
static NSString *by_place(NSEvent *self, SEL cmd, NSEventModifierFlags flags) {
    if (flags == 0) {
        // A letter stands where the layout has it, such as Z on a German keyboard.
        NSString *letter = g_applying(self, cmd, flags).lowercaseString;
        if (letter.length == 1 && [letter characterAtIndex:0] >= 'a' && [letter characterAtIndex:0] <= 'z') return letter;
        for (size_t i = 0; i < sizeof codes; i++)
            if (codes[i] == self.keyCode) return [NSString stringWithFormat:@"%c", us[i]];
    }
    return g_applying(self, cmd, flags);
}

// Call once, before the first window opens. Gives a descriptor that becomes readable when something happened.
int32_t chill_mac_start(void) {
    if (g_pipe[0] >= 0) return g_pipe[0];
    if (pipe(g_pipe) != 0) return -1;
    for (int i = 0; i < 2; i++) {
        fcntl(g_pipe[i], F_SETFL, O_NONBLOCK);
        fcntl(g_pipe[i], F_SETFD, FD_CLOEXEC);
    }
    [NSApplication sharedApplication];
    g_events = [NSMutableArray array];
    g_watcher = [ChillWatcher new];
    [NSApp addObserver:g_watcher forKeyPath:@"effectiveAppearance" options:0 context:NULL];
    [NSWorkspace.sharedWorkspace.notificationCenter addObserver:g_watcher selector:@selector(changed:)
        name:NSWorkspaceAccessibilityDisplayOptionsDidChangeNotification object:nil];
    [NSNotificationCenter.defaultCenter addObserver:g_watcher selector:@selector(launched:)
        name:NSApplicationDidFinishLaunchingNotification object:nil];
    NSAppleEventManager *events = NSAppleEventManager.sharedAppleEventManager;
    [events setEventHandler:g_watcher andSelector:@selector(link:reply:) forEventClass:kInternetEventClass andEventID:kAEGetURL];
    Method applying = class_getInstanceMethod(NSEvent.class, @selector(charactersByApplyingModifiers:));
    g_applying = (NSString *(*)(id, SEL, NSEventModifierFlags))method_getImplementation(applying);
    method_setImplementation(applying, (IMP)by_place);
    // A click anywhere else closes the panel. macOS lets every app see the mouse, though not the keyboard.
    [NSEvent addGlobalMonitorForEventsMatchingMask:NSEventMaskLeftMouseDown | NSEventMaskRightMouseDown handler:^(NSEvent *event) {
        (void)event;
        chill_mac_tell(CHILL_AWAY, 0);
    }];
    return g_pipe[0];
}

// A card with the edges of two others behind it. macOS gives it the colour of the menu bar.
static NSImage *stack_icon(void) {
    NSImage *image = [NSImage imageWithSize:NSMakeSize(18, 18) flipped:YES drawingHandler:^BOOL(NSRect all) {
        (void)all;
        [NSColor.blackColor set];
        [[NSBezierPath bezierPathWithRoundedRect:NSMakeRect(4.5, 2.25, 9, 1.5) xRadius:0.75 yRadius:0.75] fill];
        [[NSBezierPath bezierPathWithRoundedRect:NSMakeRect(3.25, 5, 11.5, 1.5) xRadius:0.75 yRadius:0.75] fill];
        [[NSBezierPath bezierPathWithRoundedRect:NSMakeRect(2, 7.75, 14, 8) xRadius:2.25 yRadius:2.25] fill];
        return YES;
    }];
    image.template = YES;
    return image;
}

// Call once the app runs: AppKit and pkg/ui put their own handlers and menu in place while it starts. For pkg/ui, quitting
// only closes the windows, and it would keep macOS from shutting down.
void chill_mac_show_icon(void) {
    NSAppleEventManager *events = NSAppleEventManager.sharedAppleEventManager;
    [events setEventHandler:g_watcher andSelector:@selector(reopen:reply:) forEventClass:kCoreEventClass andEventID:kAEReopenApplication];
    [events setEventHandler:g_watcher andSelector:@selector(quit:reply:) forEventClass:kCoreEventClass andEventID:kAEQuitApplication];
    NSMenuItem *quit = NSApp.mainMenu.itemArray.firstObject.submenu.itemArray.lastObject;
    quit.target = g_watcher;
    quit.action = @selector(quit:);
    g_icon = [NSStatusBar.systemStatusBar statusItemWithLength:NSSquareStatusItemLength];
    g_icon.button.image = stack_icon();
    g_icon.button.accessibilityLabel = @"chill";
    g_icon.button.target = g_watcher;
    g_icon.button.action = @selector(pressed:);
}

// Bit 0 is dark, 1 Reduce Motion, 2 VoiceOver.
uint32_t chill_mac_looks(void) {
    NSAppearanceName best = [NSApp.effectiveAppearance
        bestMatchFromAppearancesWithNames:@[ NSAppearanceNameAqua, NSAppearanceNameDarkAqua ]];
    return ([best isEqual:NSAppearanceNameDarkAqua] ? 1u : 0u)
        | (NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion ? 2u : 0u)
        | (NSWorkspace.sharedWorkspace.isVoiceOverEnabled ? 4u : 0u);
}

// Where a panel `width` wide goes under the icon: its left edge, and its top edge counted from the bottom of the screen.
void chill_mac_place_under_icon(float width, float *x, float *top) {
    NSWindow *bar = g_icon.button.window;
    NSScreen *screen = bar.screen ?: NSScreen.screens.firstObject;
    NSRect room = screen.visibleFrame;
    NSRect icon = bar ? bar.frame : NSMakeRect(NSMaxX(room) - 200, NSMaxY(room), 24, 24);
    CGFloat left = NSMidX(icon) - width / 2;
    *x = (float)round(fmax(NSMinX(room) + 8, fmin(left, NSMaxX(room) - width - 8)));
    *top = (float)round(NSMinY(icon) - 6);
}

// The same for the quick window: in the upper middle of the screen with the mouse, as Raycast.
void chill_mac_place_in_middle(float width, float *x, float *top) {
    NSScreen *screen = NSScreen.mainScreen ?: NSScreen.screens.firstObject;
    for (NSScreen *each in NSScreen.screens) if (NSMouseInRect(NSEvent.mouseLocation, each.frame, NO)) screen = each;
    NSRect room = screen.visibleFrame;
    *x = (float)round(NSMidX(room) - width / 2);
    *top = (float)round(NSMaxY(room) - room.size.height * 0.18);
}

// Gives the window called `title` round corners. pkg/ui makes its panels rectangles.
void chill_mac_dress(const uint8_t *title, size_t length) {
    NSString *wanted = [[NSString alloc] initWithBytes:title length:length encoding:NSUTF8StringEncoding];
    for (NSWindow *window in NSApp.windows) {
        if (![window.title isEqual:wanted]) continue;
        CALayer *layer = window.contentView.layer;
        layer.cornerRadius = 14;
        layer.cornerCurve = kCACornerCurveContinuous;
        layer.masksToBounds = YES;
        window.animationBehavior = NSWindowAnimationBehaviorUtilityWindow;
        [window invalidateShadow];
    }
}

// Brings the open window called `title` in front of every other app, with the keyboard. pkg/ui does it only for one that was
// hidden.
void chill_mac_to_front(const uint8_t *title, size_t length) {
    NSString *wanted = [[NSString alloc] initWithBytes:title length:length encoding:NSUTF8StringEncoding];
    for (NSWindow *window in NSApp.windows) {
        if (![window.title isEqual:wanted]) continue;
        if (window.isMiniaturized) [window deminiaturize:nil];
        [NSApp activateIgnoringOtherApps:YES];
        [window makeKeyAndOrderFront:nil];
        // Even if macOS doesn't let the app become the active one.
        [window orderFrontRegardless];
    }
}

// An app with a window belongs in the Dock and in Command-Tab. One with only an icon doesn't.
void chill_mac_set_in_dock(bool on) {
    [NSApp setActivationPolicy:on ? NSApplicationActivationPolicyRegular : NSApplicationActivationPolicyAccessory];
}

bool chill_mac_opens_at_login(void) { return SMAppService.mainAppService.status == SMAppServiceStatusEnabled; }

static NSString *const LOGIN_DECIDED = @"openAtLoginDecided";

// False if macOS refused.
bool chill_mac_open_at_login(bool on) {
    [NSUserDefaults.standardUserDefaults setBool:YES forKey:LOGIN_DECIDED];
    SMAppService *app = SMAppService.mainAppService;
    return on ? [app registerAndReturnError:nil] : [app unregisterAndReturnError:nil];
}

// Turns it on, unless it was ever turned on or off before.
void chill_mac_open_at_login_once(void) {
    if (![NSUserDefaults.standardUserDefaults boolForKey:LOGIN_DECIDED]) chill_mac_open_at_login(true);
}

// Whether the key that was pressed last is still held down, and only repeats itself.
bool chill_mac_key_repeats(void) { return NSApp.currentEvent.type == NSEventTypeKeyDown && NSApp.currentEvent.isARepeat; }
