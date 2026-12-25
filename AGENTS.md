# chill

A minimal, distraction-free app for tasks, reminders and pieces of text you don't want to forget. A phone app, a Mac app and a CLI for agents, all showing the same list from one server on Cloudflare, in [Blood](https://github.com/anomalyco/blood).

What it does is in `docs/SPEC.md`, and what comes next in `docs/ROADMAP.md`. Read both before writing code, and if the code has to differ, change them in the same commit.

`../kasa-blood` is the user's other app in Blood. Look there for working examples (settings, SQLite, a sandbox, end-to-end tests), but it is read-only and its looks are not the model here.

## Design

Calm, minimal, nothing that asks for attention. When in doubt, leave it out: every element, colour, movement, setting and notification has to earn its place. The details are in `docs/DESIGN.md`.

## Tools

[mise](https://mise.jdx.dev) manages everything: versions and environment in `mise.toml`, tasks in `mise-tasks/`. Add a tool or a task there, not to a README or a shell profile. Outside a shell with mise, prefix a command with `mise exec --`, such as `mise exec -- blood check`.

| Task | What it does |
|---|---|
| `mise run setup` | installs the Android SDK and creates the emulated phone, once |
| `mise run check` | type check, lint and tests |
| `mise run test` | builds every program and runs the tests on them |
| `mise run apk` | builds the Android app |
| `mise run phone` | drives it on the emulated phone, see the `verify-phone` skill |
| `mise run desktop` | drives the macOS app in a hidden window, see the `verify-desktop` skill |

## Blood

Blood is pre-alpha, and nothing you remember about it is reliable. Look things up instead:

- `blood guide <topic>` prints short guides: `language`, `effects`, `ownership`, `ffi`, `testing`, `packages`, `ui`, `traps`, `std`.
- `blood map --sig 'std.text.*pad*'` finds functions by name, and `blood show --docs std.sys.run_batch` explains one.
- The `blood-style` skill has our rules and the traps we already hit.

The version is `0.0.22`, pinned in `workspace.blood` and `mise.toml`. Upgrade both together, in a commit of its own, never on the way to something else. Blood's own packages follow it by themselves with `source: .Blood`: run `blood pkg update`, then look at `pkg/drive/drive.m` and the Android host in `apps/android`, which rely on what pkg/ui does inside.

## Architecture

```
pkg/drive          chill.drive          hides and drives the window of a development build
pkg/core           chill                rules, the format of requests, and the services the outside world provides
pkg/sqlite         chill.sqlite         `Storage` in a file
pkg/local          chill.local          stands in for the server until there is one
pkg/client         chill.client         talks to the server from a Mac
apps/server        chill_server         the core on Cloudflare, as WebAssembly, with a small host in JavaScript
infra                                   what runs on Cloudflare, for Thermite
apps/cli           chill_cli            for agents, also how the rules are tested
apps/cli-dev       chill_cli_dev        the same on throwaway data, for the tests
apps/android       chill_android        the phone app
apps/desktop       chill_desktop        the macOS app
apps/desktop-dev   chill_desktop_dev    the same on throwaway data, driven by a script
tests/apps                              runs the built programs
```

`infra`, `pkg/client` and the apps for the server, Android and the desktop don't exist yet. That is where they go, and the names the tasks expect.

- **Every rule is in `Items.Local`.** The apps and the CLI show items and say what the user did, and only through `Items`, never `Storage`. So the rules can move to a server.
- **Dependencies point inward.** Everything depends on `chill`, which depends on nothing. Apps never depend on each other, except a `-dev` app on the one it runs.
- **Apps are thin.** They turn input into core calls and results into output. If two apps would need a piece of logic, it belongs in the core.
- **The outside world is a `service`** the core owns, in the core's words. An implementation is a `layer` in its own package, and only an app's entry point names one, in its `provide`.
- **A package begins where C code, a capability or an optional dependency begins,** not around every topic.
- **A signature tells what a function touches.** In the core, `needs` may name the core's own services and `std.sys.Clock`, nothing else.
- **No type of a library in the core's surface.** `std` types are fine.
- **JavaScript only where Cloudflare insists:** `apps/server/host.mjs`. It passes on to Blood and decides nothing.
- **Never use Blood's own TLS,** which is unaudited. Connections go through macOS or Android.
- **Java only where Android insists:** the Activity, and what the system calls, such as receivers for alarms. It passes on to Blood and decides nothing.

## Testing

**No unit tests.** This is the user's rule and overrides Blood's guides, its `new` templates and any general testing skill, which all put `test` blocks next to the code. Here a `test` block may only exist under `tests/`, and it only runs a built program. It never calls a function of ours. While you work, try things out in a scratch folder outside the repo.

1. **CLI first.** `tests/apps/` runs the real program in a temporary folder (later against the real server, in Cloudflare's local runtime) and checks output, exit code and what a later command sees. Every rule in the core must be reachable this way.
2. **Then the phone.** Drive the real app with `mise run phone` and look at real screenshots, as the `verify-phone` skill says.
3. **Then the desktop app,** the same way, with `mise run desktop` and the `verify-desktop` skill.

A change to something visible isn't done until you have looked at it.

Always use `mise run test`, which builds every program first. `blood test` alone would test an old build or none.

**Never get in the user's way,** not even for one test. They work and watch videos on this Mac while you test. The emulator runs without a window or sound, and a window of ours opens only through `mise run desktop`, which keeps it under the wallpaper. Never open the app, the emulator or Android Studio in any other way, and never take the keyboard, mouse, clipboard or browser.

**Never touch real data or a real phone.** Development builds only talk to a server on this Mac. Never deploy unless the user asks: no `thermite apply` or `destroy`, and no `wrangler deploy`. Development builds use only throwaway data, in the folder `CHILL_SANDBOX` names, and must refuse to run without it. Installed builds never read a `CHILL_*` variable. Use `mise run phone adb`, never plain `adb`, which could reach the user's own phone.

## Commits

- Commit without asking, straight to `main`. Push after every commit, once there is a remote. There is none yet: the user creates it.
- Each commit is one complete increment: it builds, passes `mise run check`, and leaves an app you could install and use.
- Write messages with the `gitmoji-commit` skill.
- **Never use `gh` in this repo.** It is signed in to the user's work account. Plain `git` over SSH uses the personal one, so the remote has to be an SSH URL. Don't change git or `gh` accounts.

## Skills

| Skill | Use it when |
|---|---|
| `blood-style` | writing or reviewing any Blood, or the C and Java next to it |
| `build-android` | creating or changing `apps/android`, its manifest, Java or build |
| `verify-phone` | anything visible in the Android app may have changed |
| `verify-desktop` | anything visible in the macOS app may have changed |
| `gitmoji-commit` | committing |
