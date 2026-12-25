---
name: build-android
description: How the chill Android app is put together and built from Blood without Gradle, with a package.blood, entry points, manifest and Activity that are known to work. Use when creating or changing apps/android, its manifest, Java, resources, permissions, reminders or build, when an APK fails to build, install or start, and when upgrading Blood.
---

# Build the Android app

Blood compiles to one `libchill.so`, which `ui.android` draws with Vulkan into a `BloodView`. A small Java Activity shows that view. `mise run apk` puts it together with Google's own tools, without Gradle, and prints where the APK is. To see it run, use the `verify-phone` skill.

Everything below was built and run once on Blood 0.0.22, in a throwaway app with a button. The README of `ui.android` has the rest: text fields, insets, Back, fonts, screen readers, saving state. Read it from the locked version, not from GitHub, where it is ahead of ours:

```sh
$(blood pkg info ui.android | awk '$1 == "cached:" { print $2 }')/README.md
```

## Files

```
apps/android/package.blood
apps/android/main.blood            namespace chill_android, the exports below
apps/android/AndroidManifest.xml   package="dev.diachkow.chill"
apps/android/java/dev/diachkow/chill/MainActivity.java
apps/android/res/                  if there are any
```

The task copies the C host and headers of `ui.android` next to them, because Blood takes C only from inside the package. They are in `.gitignore`: never edit them, and never commit them. `BloodView` and its Java come straight from the package.

```blood
Package {
    name: "chill-android"
    deps: [
        Dep { name: "ui", source: .Blood, allow_ffi: true, allow_callbacks: ["blood_ui_live_relayout_cb"] }
        Dep { name: "ui.android", source: .Blood, allow_ffi: true }
        Dep { name: "ui.tokens", source: .Blood }
    ]
    ffi: Ffi {
        symbols: ["blood_android_*", "JNI_OnLoad"]
        common: Link {
            c_sources: [
                "android/host/native_activity.c"
                "android/host/vulkan_android.c"
                "android/host/vulkan_text_android.c"
                "android/host/text_android.c"
                "android/host/text_atlas_android.c"
            ]
            include_dirs: ["android"]
            c_flags: ["-std=c23", "-DBLOOD_ANDROID_VIEW"]
            libs: ["android", "log", "m", "dl"]
        }
    }
}
```

Leave out `bootstrap_android.c`: it is for an app without Java.

## Entry points

There is no `main`. Android calls these, and the state lives in a box behind the handle:

```blood
extern service Bridge { fn register(vm: u64) -> i32 = "blood_android_register_view"; }

struct State { model: Model, surface: ui.android.Surface<Msg> }

@export("JNI_OnLoad")
pub fn load(vm: u64, reserved: u64) -> i32 {
    let _ = reserved
    provide { Bridge } { Bridge.register(vm) }
}

@export("blood_android_open")
pub fn open(snapshot: [u8]) -> u64 {
    let _ = snapshot
    std.hot.box_new<State>(State { model: Model {}, surface: ui.android.Surface.new<Msg>(256, .Dark) })
}

@export("blood_android_close")
pub fn close(handle: u64) -> bool { std.hot.try_box_drop<State>(handle) }

@export("blood_android_snapshot")
pub fn snapshot(handle: u64, mut out: [u8]) -> u64 { let _ = handle; let _ = out.len(); 0 }

@export("blood_android_event")
pub fn event(handle: u64, kind: u32, mods: u32, a: i32, b: i32, now_ns: u64, reduce_motion: bool, text: [u8]) -> u32 {
    let _ = reduce_motion
    let .Some(s) = std.hot.try_box_take<State>(handle) else { return 0 }
    defer { std.hot.box_put<State>(handle, move s) }
    if kind == ui.android.EV_EDGES {
        if ui.android.Edges.decode(text) is .Some(e) { s.model.top = e.combined().top; s.surface.inner.window.invalidate() }
    } else {
        let ev = ui.engine.HostEvent { kind, mods, a, b, t_ns: now_ns }
        ui.android.route_with(mut s.surface.inner.window, mut s.model, ev, draw, on)
    }
    if kind == ui.engine.EV_TICK { provide { ui.WindowHost } { s.surface.frame_with(s.model, handle, draw) } }
    s.surface.requests(0, false)
}
```

- `draw` is `fn(Model, mut ui.View<Msg>)`, and `on` is `fn(mut Model, move Msg, move ui.Cmds<Msg>) -> ui.Cmds<Msg>`.
- The app draws behind the status bar and the navigation bar, so keep `EV_EDGES`.
- An export can't have `needs`: it provides what it uses. These functions are what `main` is elsewhere, the only place that names a layer.

## Activity

```java
public final class MainActivity extends Activity {
    static { System.loadLibrary("chill"); }

    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        BloodView view = new BloodView(this);
        view.setId(1); // the same each time, so Android gives the view its state back
        setContentView(view);
    }
}
```

In the manifest it is `.MainActivity` with `android:exported="true"`, `android:windowSoftInputMode="adjustResize"` and the `MAIN` and `LAUNCHER` intent filter, under the theme `@android:style/Theme.DeviceDefault.NoActionBar`. The versions of Android are not in the manifest but in `mise-tasks/apk`: from 9 (API 28, the oldest Blood can do) to 16 (API 36).

## Signing

Every APK is signed with the debug key in `.android/debug.keystore`. Android only updates an app signed with the same key: with another one the user has to uninstall it, **and loses its data**. So before the app goes on the user's own phone for real use, agree on a key of its own and where it is backed up.

## Not tried yet

No one has tested these here: reminders with `AlarmManager` and the permissions they need, text fields, storage on the phone, a widget. Try each in a scratch folder before planning on it.
