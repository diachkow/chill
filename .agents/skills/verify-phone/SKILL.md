---
name: verify-phone
description: Check the chill Android app by running it on the emulated phone, tapping through it and looking at real screenshots. Use after every change that could affect the Android app (layout, touch, theme, reminders, core behaviour it shows), and whenever asked how it looks or whether it works, even if screenshots aren't mentioned.
---

# Verify the Android app

`mise run phone` drives an emulated Pixel 8 with Android 16. It has no window and no sound, so it never gets in the user's way. It uses the real GPU, starts in about 15 seconds, and takes 4 GB of memory while it is on.

## Loop

```sh
mise run phone start            # build, install and open. Starts the phone if it is off
mise run phone shot home        # prints the PNG path
mise run phone tap 540 330
mise run phone type "buy milk"
mise run phone shot typed
mise run phone stop             # when done: it keeps using memory and some CPU
```

1. **Open every PNG with the `read` tool.** A screenshot nobody looked at is not verification.
2. Compare it with `docs/DESIGN.md`.
3. Fix, `start` again, and take the same shots. Data survives `start`: to begin from nothing, `reset` and then `start`.
4. Repeat in the other theme: `look light`, `look dark`.
5. `stop`, and say what you checked and what you couldn't.

Cover the state you changed plus its neighbours: nothing entered yet, a long list, a very long text, the keyboard open, large text (`mise run phone adb shell settings put system font_scale 1.5`, and back to `1.0`).

## Commands

`mise run phone` alone lists them. What they don't say:

- `tap`, `hold` and `swipe` count in pixels of the original PNG, 1080 × 2400. The `read` tool may show it smaller and then says what to multiply by. One dp is 2.625 pixels.
- `type` can only send ASCII, a limit of Android's `input`.
- `tree` shows the app's content only if the app exports `blood_android_reader`: see "Screen readers" in the README of `ui.android`. Without it there is one empty view.
- `log` holds what the app and Android said since `start`, crashes too.

## Reminders

Move the clock instead of waiting, and put it back afterwards:

```sh
mise run phone adb root         # once after each start of the phone
mise run phone adb shell 'settings put global auto_time 0; date 010109002027.00'   # 1 January 2027, 9:00
mise run phone adb shell cmd statusbar expand-notifications
mise run phone shot shade
mise run phone adb shell cmd statusbar collapse
mise run phone adb shell settings put global auto_time 1
```

`mise run phone adb shell dumpsys alarm` lists what the app has scheduled. A reminder also has to survive the app being closed, the phone restarting (`… adb reboot`) and sleep (`… adb shell dumpsys deviceidle force-idle`).

## Limits

These need the user and their own phone: how it feels under a finger, real battery savers, which some makers add and which stop reminders, vibration and sound. Ask instead of claiming them.
