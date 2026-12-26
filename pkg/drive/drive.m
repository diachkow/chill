// Lets `mise run desktop` drive the window without ever showing it, or taking the user's keyboard, mouse, clipboard or
// browser. Only development apps link this file.
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#include <fcntl.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <unistd.h>

static bool g_less_motion, g_less_transparency;

static IMP replace(Class class, SEL name, IMP with) { return method_setImplementation(class_getInstanceMethod(class, name), with); }

// For methods with one argument or none. Not an `id`, or ARC would retain what may not be an object.
static void nothing(id self, SEL cmd, long argument) { (void)self; (void)cmd; (void)argument; }
static BOOL never(id self, SEL cmd) { (void)self; (void)cmd; return NO; }
static BOOL less_motion(id self, SEL cmd) { (void)self; (void)cmd; return g_less_motion; }
static BOOL less_transparency(id self, SEL cmd) { (void)self; (void)cmd; return g_less_transparency; }

// Under the wallpaper, on whatever desktop is in front, however the app opens its window. macOS 26 lets no app put a
// window on another desktop, not even its own. tools/capture.swift still sees it here, and fails if it is higher up.
static void (*g_set_level)(id, SEL, NSInteger);
static void set_hidden_level(id self, SEL cmd, NSInteger level) {
    (void)level;
    g_set_level(self, cmd, CGWindowLevelForKey(kCGDesktopWindowLevelKey) - 10); // the wallpaper itself is at - 1
}
static void (*g_order_front)(id, SEL);
static __weak NSWindow *g_front; // the last one shown, which is the one that commands are for
static void show_hidden(NSWindow *self, SEL cmd, id sender) {
    (void)cmd; (void)sender;
    g_front = self;
    self.level = 0;
    self.collectionBehavior = NSWindowCollectionBehaviorCanJoinAllSpaces | NSWindowCollectionBehaviorStationary
        | NSWindowCollectionBehaviorIgnoresCycle | NSWindowCollectionBehaviorFullScreenAuxiliary;
    self.ignoresMouseEvents = YES;
    g_order_front(self, @selector(orderFrontRegardless));
}
static void show_hidden_regardless(NSWindow *self, SEL cmd) { show_hidden(self, cmd, nil); }

// macOS stops the clock of a window nobody can see. The clock of the screen goes on.
static CADisplayLink *screen_clock(NSWindow *self, SEL cmd, id target, SEL selector) {
    (void)self; (void)cmd;
    return [NSScreen.screens.firstObject displayLinkWithTarget:target selector:selector];
}

// Stands in for an icon in the user's menu bar. `icon` presses it.
@interface DriveIcon : NSObject
@property NSButton *button;
@end
@implementation DriveIcon
@end
static DriveIcon *g_icon;
static id own_icon(id self, SEL cmd, CGFloat length) {
    (void)self; (void)cmd; (void)length;
    g_icon = [DriveIcon new];
    g_icon.button = [NSButton new];
    return g_icon;
}

// The user's clicks in other apps are none of our business.
static id see_nothing(id self, SEL cmd, NSEventMask mask, id handler) {
    (void)self; (void)cmd; (void)mask; (void)handler;
    return nil;
}

static BOOL (*g_set_policy)(id, SEL, NSInteger);
static BOOL prohibit(id self, SEL cmd, NSInteger policy) {
    (void)policy;
    return g_set_policy(self, cmd, NSApplicationActivationPolicyProhibited);
}

static void activate(id self, SEL cmd, BOOL others) {
    (void)self; (void)cmd; (void)others;
    fprintf(stderr, "would come to the front\n");
}

static NSPasteboard *own_pasteboard(id self, SEL cmd) {
    (void)self; (void)cmd;
    return [NSPasteboard pasteboardWithName:@"dev.diachkow.chill.debug"];
}

static BOOL open_nothing(id self, SEL cmd, NSURL *url) {
    (void)self; (void)cmd;
    fprintf(stderr, "would open %s\n", url.absoluteString.UTF8String);
    return YES;
}

static void post_key(NSWindow *window, unsigned short code, NSString *typed, NSEventModifierFlags flags) {
    for (int up = 0; up < 2; up++)
        [NSApp postEvent:[NSEvent keyEventWithType:up ? NSEventTypeKeyUp : NSEventTypeKeyDown location:NSZeroPoint
                             modifierFlags:flags timestamp:NSProcessInfo.processInfo.systemUptime
                             windowNumber:window.windowNumber context:nil characters:typed
                             charactersIgnoringModifiers:typed isARepeat:NO keyCode:code] atStart:NO];
}

// The keys that type something on a US keyboard, without Shift and with it.
static NSString *const us = @"`1234567890-=qwertyuiop[]\\asdfghjkl;'zxcvbnm,./";
static NSString *const shifted = @"~!@#$%^&*()_+QWERTYUIOP{}|ASDFGHJKL:\"ZXCVBNM<>?";
static const uint8_t codes[] = {50, 18, 19, 20, 21, 23, 22, 26, 28, 25, 29, 27, 24, 12, 13, 14, 15, 17, 16, 32, 34, 31, 35, 33,
                                30, 42, 0, 1, 2, 3, 5, 4, 38, 40, 37, 41, 39, 6, 7, 8, 9, 11, 45, 46, 43, 47, 44};

// press <key>, such as l, G, ?, ctrl+d, shift+tab or enter.
static void press(NSWindow *window, NSString *name) {
    NSEventModifierFlags flags = 0;
    NSArray<NSString *> *parts = name.length > 1 ? [name componentsSeparatedByString:@"+"] : @[ name ];
    for (NSString *part in parts) {
        if ([part isEqual:@"shift"]) flags |= NSEventModifierFlagShift;
        if ([part isEqual:@"ctrl"]) flags |= NSEventModifierFlagControl;
        if ([part isEqual:@"alt"]) flags |= NSEventModifierFlagOption;
        if ([part isEqual:@"cmd"]) flags |= NSEventModifierFlagCommand;
    }
    NSString *key = parts.lastObject;
    NSDictionary<NSString *, NSNumber *> *named = @{
        @"enter" : @36, @"tab" : @48, @"space" : @49, @"backspace" : @51, @"escape" : @53, @"delete" : @117, @"home" : @115,
        @"end" : @119, @"pageup" : @116, @"pagedown" : @121, @"left" : @123, @"right" : @124, @"down" : @125, @"up" : @126
    };
    if (named[key]) { post_key(window, named[key].unsignedShortValue, @"", flags); return; }
    NSUInteger at = key.length == 1 ? [us rangeOfString:key].location : NSNotFound;
    if (at == NSNotFound && key.length == 1) {
        at = [shifted rangeOfString:key].location;
        flags |= NSEventModifierFlagShift;
    }
    if (at == NSNotFound) { fprintf(stderr, "no key %s\n", name.UTF8String); return; }
    // The menu's own keys only work in the app that has the keyboard.
    if (flags == NSEventModifierFlagCommand && [key isEqual:@"q"]) {
        NSMenu *menu = NSApp.mainMenu.itemArray.firstObject.submenu;
        [menu performActionForItemAtIndex:menu.numberOfItems - 1];
        return;
    }
    if (flags == NSEventModifierFlagCommand && [key isEqual:@"w"]) { [window performClose:nil]; return; }
    post_key(window, codes[at], [(flags & NSEventModifierFlagShift) ? shifted : us substringWithRange:NSMakeRange(at, 1)], flags);
}

static void drive(NSString *line) {
    NSWindow *window = g_front.isVisible ? g_front : nil;
    for (NSWindow *each in NSApp.windows) if (!window && each.isVisible) window = each;
    NSArray<NSString *> *words = [line componentsSeparatedByString:@" "];
    NSString *what = words[0];
    if ([what isEqual:@"icon"]) {
        [g_icon.button sendAction:g_icon.button.action to:g_icon.button.target];
    } else if (!window) {
        fprintf(stderr, "no window for %s\n", line.UTF8String);
    } else if ([what isEqual:@"press"] && words.count == 2) {
        press(window, words[1]);
    } else if ([what isEqual:@"type"] && line.length > 5) { // type <text>, without the keys that type it
        [[line substringFromIndex:5] enumerateSubstringsInRange:NSMakeRange(0, line.length - 5)
            options:NSStringEnumerationByComposedCharacterSequences
            usingBlock:^(NSString *letter, NSRange at, NSRange around, BOOL *stop) {
                (void)at; (void)around; (void)stop;
                post_key(window, 0xff, letter, 0);
            }];
    } else if ([what isEqual:@"paste"] && line.length > 6) {
        [NSPasteboard.generalPasteboard clearContents];
        [NSPasteboard.generalPasteboard setString:[line substringFromIndex:6] forType:NSPasteboardTypeString];
        post_key(window, 9, @"v", NSEventModifierFlagCommand);
    } else if ([what isEqual:@"click"] && words.count == 3) { // click <x> <y>, from the top left of the window
        NSPoint at = NSMakePoint(words[1].doubleValue, window.contentView.bounds.size.height - words[2].doubleValue);
        for (int up = 0; up < 2; up++)
            [NSApp postEvent:[NSEvent mouseEventWithType:up ? NSEventTypeLeftMouseUp : NSEventTypeLeftMouseDown location:at
                                 modifierFlags:0 timestamp:NSProcessInfo.processInfo.systemUptime
                                 windowNumber:window.windowNumber context:nil eventNumber:0 clickCount:1 pressure:1] atStart:NO];
    } else if ([what isEqual:@"resize"] && words.count == 3) {
        [window setContentSize:NSMakeSize(words[1].doubleValue, words[2].doubleValue)];
        [window center]; // or a large one would hang off the screen
    } else if ([what isEqual:@"focus"]) { // as if you had left the window and come back
        [NSNotificationCenter.defaultCenter postNotificationName:NSWindowDidResignKeyNotification object:window];
        // Not in the same frame, or nobody would notice.
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 100 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
            [NSNotificationCenter.defaultCenter postNotificationName:NSWindowDidBecomeKeyNotification object:window];
        });
    } else if ([what isEqual:@"look"] && words.count >= 2) { // look light|dark [less-motion] [less-transparency]
        g_less_motion = [words containsObject:@"less-motion"];
        g_less_transparency = [words containsObject:@"less-transparency"];
        NSApp.appearance = [NSAppearance appearanceNamed:[words[1] isEqual:@"light"] ? NSAppearanceNameAqua : NSAppearanceNameDarkAqua];
    }
}

// Call before anything else touches AppKit. Then every line written to the pipe at `path` is a command.
bool chill_drive_start(const char *path) {
    // Open for writing too, or it would end with the first writer. With read(), because a thread waiting in stdio holds a
    // lock that exit() wants, and the app would hang when it quits.
    int pipe = open(path, O_RDWR | O_CLOEXEC);
    if (pipe < 0) return false;
    replace(NSApplication.class, @selector(activateIgnoringOtherApps:), (IMP)activate);
    replace(NSApplication.class, @selector(activate), (IMP)nothing);
    // The menu has them, on keys that `press` can send too: they hide other apps or change the desktop.
    replace(NSApplication.class, @selector(hide:), (IMP)nothing);
    replace(NSApplication.class, @selector(hideOtherApplications:), (IMP)nothing);
    replace(NSApplication.class, @selector(unhideAllApplications:), (IMP)nothing);
    replace(NSWindow.class, @selector(toggleFullScreen:), (IMP)nothing);
    replace(NSWindow.class, @selector(performMiniaturize:), (IMP)nothing);
    g_set_level = (void (*)(id, SEL, NSInteger))replace(NSWindow.class, @selector(setLevel:), (IMP)set_hidden_level);
    g_order_front = (void (*)(id, SEL))replace(NSWindow.class, @selector(orderFrontRegardless), (IMP)show_hidden_regardless);
    replace(NSWindow.class, @selector(orderFront:), (IMP)show_hidden);
    replace(NSWindow.class, @selector(makeKeyAndOrderFront:), (IMP)show_hidden);
    replace(NSWindow.class, @selector(displayLinkWithTarget:selector:), (IMP)screen_clock);
    replace(NSWindow.class, @selector(canBecomeKeyWindow), (IMP)never);
    replace(NSWindow.class, @selector(canBecomeMainWindow), (IMP)never);
    // pkg/ui's panels say for themselves that they can, and would take the keyboard out of the app in front.
    Class panel = NSClassFromString(@"UiPanel");
    if (!panel) return false;
    replace(panel, @selector(canBecomeKeyWindow), (IMP)never);
    replace(NSStatusBar.class, @selector(statusItemWithLength:), (IMP)own_icon);
    replace(object_getClass(NSEvent.class), @selector(addGlobalMonitorForEventsMatchingMask:handler:), (IMP)see_nothing);
    g_set_policy = (BOOL (*)(id, SEL, NSInteger))replace(NSApplication.class, @selector(setActivationPolicy:), (IMP)prohibit);
    replace(object_getClass(NSPasteboard.class), @selector(generalPasteboard), (IMP)own_pasteboard);
    replace(NSWorkspace.class, @selector(openURL:), (IMP)open_nothing);
    replace(NSWorkspace.class, @selector(accessibilityDisplayShouldReduceMotion), (IMP)less_motion);
    replace(NSWorkspace.class, @selector(accessibilityDisplayShouldReduceTransparency), (IMP)less_transparency);
    [NSThread detachNewThreadWithBlock:^{
        NSMutableData *line = [NSMutableData data];
        char byte;
        while (read(pipe, &byte, 1) == 1) {
            if (byte != '\n') { [line appendBytes:&byte length:1]; continue; }
            NSString *command = [[NSString alloc] initWithData:line encoding:NSUTF8StringEncoding];
            line.length = 0;
            if (command) dispatch_async(dispatch_get_main_queue(), ^{ drive(command); });
        }
    }];
    return true;
}
