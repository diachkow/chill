---
name: build-android
description: How the chill Android app is put together and built from Blood without Gradle, what its Java does, and the traps already hit with text fields, focus, screen readers, alarms and notifications. Use when changing apps/android, pkg/phone, the manifest, Java, resources, permissions, reminders or the build, when an APK fails to build, install or start, and when upgrading Blood.
---

# The Android app

Blood compiles to one `libchill.so`, which `ui.android` draws with Vulkan into a `BloodView`. A small Java Activity shows that view. `mise run apk` puts it together with Google's own tools, without Gradle, and prints where the APK is. To see it run, use the `verify-phone` skill.

The README of `ui.android` explains the rest: fields, insets, Back, fonts, screen readers. Read the locked version, not GitHub, where it is ahead of ours:

```sh
cat "$(mise exec -- blood pkg info ui.android | awk '$1 == "cached:" { print $2 }')/README.md"
```

## Where things are

```
apps/android/main.blood      what Android calls, and the only place that names a layer
apps/android/state.blood     what each tap does. No drawing, no services
apps/android/swipe.blood     throwing the front card away. `main.blood` moves it, frame by frame
apps/android/{window,stack,sheet,controls}.blood   the screens
apps/android/AndroidManifest.xml, res/
pkg/phone/phone.blood        notifications and the alarm, as services
pkg/phone/phone.c            calls the static methods of Phone.java
pkg/phone/java/              Phone (the Application), MainActivity, Wake (the receiver), Widget
```

`mise run apk` copies the C host of `ui.android` and SQLite's source into `apps/android`, because Blood takes C only from the app's own package. They are in `.gitignore`: never edit or commit them. The version of the app is the number of commits, since Android refuses an update with a lower one.

## How it runs

- **There is no `main`.** Android calls the exports in `main.blood`, and the open app lives in a box behind the handle. An export can't have `needs`: it provides extern services and layers itself, and passes them on.
- `on` only changes the state. What needs a service goes into `asks` or `wishes`, and `settle` does it after each event.
- **Reminders:** every answer sets one exact alarm, for `chill.next_reminder`. `Wake` receives it, and also a restart, an update, and a changed clock or time zone. All of them just call `look`, which reminds and sets the next alarm. So nothing depends on the app being open.
- **The widget** is filled by every answer too, through `chill.phone.show_first`. While there is one, the alarm rings at midnight as well, since Android tells a closed app nothing about a new day. Its layout is Android's own XML, as Blood can't draw there.
- Java passes on and decides nothing. Android calls Blood through `Phone.look`, `Phone.finish`, and events posted to the view.

## Traps

| You see | Because | Do |
|---|---|---|
| Android's text field is invisible after the keyboard moved it | Android skips the parts of a window over a `SurfaceView` | the `gatherTransparentRegion` in `MainActivity` |
| the text slides over what is around it while the keyboard moves | the field follows some frames later than Blood | Blood draws the text meanwhile: `moves_until` in `main.blood` |
| the keyboard closes and comes back when you press a button | pressing takes the focus | `take` gives it back in the same event |
| the whole screen is slightly darker | Android marks a focused view once a hardware key was used | `setDefaultFocusHighlightEnabled(false)` |
| Back does nothing over the sheet or the dialog | what lies on top hides the keys of the page | bind Escape in it too: `leave_with_back` |
| a screen reader, or `mise run phone tree`, misses a button | on Android its name is the text inside it. `v.describe` doesn't count, nor does decorative text | `called` in `controls.blood` |
| text is cut or broken differently from frame to frame | Blood guesses a width the first time, and looks it up for the next pass | measure single words or letters, never something that depends on another width |
| the last line of a text in a field is missing | the line height of the field and of Blood differ | `line_height` in `main.blood` asks for Blood's |
| `INSTALL_FAILED_VERSION_DOWNGRADE` | the phone has a build with more commits | uninstall it on the emulated phone |

## Signing and publishing

- `mise run apk` signs with the debug key in `.android/debug.keystore`. That is for the emulated phone only.
- `mise run release` signs with the user's own key in `~/.config/chill/release.keystore`, whose password is in the Keychain, and publishes the APK as a GitHub release. Obtainium on the phone finds it there. **Run it only when the user asks,** and never replace or delete that key: Android updates an app only with one signed by the same key. With another one the user has to uninstall it, and loses the items.
- To try a change to that script, put a fake `security` and `curl` first in `PATH`, and set `HOME` to a throwaway folder.
