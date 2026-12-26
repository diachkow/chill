---
name: verify-desktop
description: Check the chill macOS app by running it in a hidden window, pressing keys and looking at real macOS screenshots. Use after every change that could affect the desktop app (UI, keys, theme, core behaviour it shows), and whenever asked how it looks, whether it works, or to debug something visual, even if screenshots aren't mentioned.
---

# Verify the macOS app

`mise run desktop` runs the development build on throwaway data. Its window is real, but lies under the wallpaper, so the user never sees it, and it never takes their keyboard, mouse, clipboard or browser. **Start the app in no other way.**

## Loop

```sh
mise run desktop reset          # wipe the throwaway data
mise run desktop start          # build and launch
mise run desktop shot home      # prints the PNG path
mise run desktop press tab space
mise run desktop type "buy milk"
mise run desktop shot typed
mise run desktop stop
```

1. **Open every PNG with the `read` tool.** A screenshot nobody looked at is not verification.
2. Compare it with `docs/DESIGN.md`.
3. Fix, `start` again (it rebuilds and restarts), and take the same shots.
4. Repeat in the other theme: `look light`, `look dark`. It only shows if the app follows the system.
5. `stop`, and say what you checked and what you couldn't.

## Commands

`mise run desktop` alone lists them. What they don't say:

- `press` takes a key by its place on a US keyboard. A sequence is separate keys: `press g g`.
- `type` writes into the focused field only.
- `click` counts in points from the top left corner of the window. In a screenshot that is `x / 2 - 24` and `y / 2 - 24` on a Retina display.
- There are three windows: the main one, the panel (`icon` opens it) and the quick window (`press cmd+n`). Commands go to the one that opened last, and `shot` shows that one alone. `press cmd+o` in the panel brings the main one back.
- `build/desktop/log` says `would come to the front` when the app asks for that. In a screenshot, a window behind another app looks the same as one in front.
- Reminders are written there too. `CHILL_NOW='2027-01-05 14:30' mise run desktop start` moves the clock.
- To look at many items, fill the same data with the CLI: `CHILL_SANDBOX=$PWD/build/desktop build/chill-dev add …`.
- `tree` prints what VoiceOver sees. The terminal needs the Accessibility permission. It says what exists, the screenshot says whether it looks right. You need both.

## How it stays hidden

The development app, `apps/desktop-dev`, calls `chill.drive.start()` first in `main`, before anything touches AppKit, and ends if that is false. `pkg/drive/drive.m` then keeps every window ten levels below the desktop. Two things that don't work, so don't try them again:

- **Another desktop (Space).** macOS 26 lets no app move a window to one, not even its own, unless System Integrity Protection is off.
- **One level below the desktop.** The wallpaper itself is there, and the window lies on top of it. In full screen, where the user often is, that mistake doesn't show.

`shot` fails if a window is above the wallpaper. If that ever happens, `stop` at once and fix it first.

## Limits

- Don't use `screencapture`. `shot` captures only our window, over a deliberately harsh striped backdrop, and nothing else of the user's screen.
- `shot` waits until everything is at rest. A flash or a jump on the way doesn't show.
- Window buttons look grey, because the app never comes to the front. That is expected.
- A notification of the app would appear in front of the user. The development build must not post any.
- The menu bar icon itself, the notification centre, `chill://` links and opening at login only exist in the installed app.
- These need the user: a real keyboard, the menus, how movements feel. Ask instead of claiming them.

## Problems

- *No Screen Recording permission:* the user must grant it to their terminal in System Settings → Privacy & Security, then restart the terminal.
- *No window:* the display is asleep or locked.
- *The app exited during startup:* the log is printed, and kept in `build/desktop/log`.
