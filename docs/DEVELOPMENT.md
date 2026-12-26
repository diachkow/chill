# Developing chill

chill is written in [Blood](https://github.com/anomalyco/blood), a young language that still changes with every version. The phone app, the Mac app and the command line share one core. [SPEC.md](SPEC.md) says what they do, [DESIGN.md](DESIGN.md) how they look, and [ROADMAP.md](ROADMAP.md) what comes next.

## Set up

You need a Mac with Apple silicon, Xcode, and [mise](https://mise.jdx.dev), which installs the rest:

```sh
mise trust
mise install      # Blood, Java and Android's installer
mise run setup    # the Android SDK and an emulated phone, 6.5 GB. Asks you to accept Google's licences
```

Only the phone app needs the last one. The SDK goes into mise's own folder, and the phone into `.android` here, where it grows to a few more GB. Nothing else on your Mac changes.

## Tasks

[mise](https://mise.jdx.dev) manages everything: versions and environment in `mise.toml`, tasks in `mise-tasks/`. Add a tool or a task there, not to a shell profile.

| Task | What it does |
|---|---|
| `mise run setup` | installs the Android SDK and creates the emulated phone, once |
| `mise run check` | type check, lint and tests. Before every commit |
| `mise run test` | builds every program and runs the few tests there are |
| `mise run desktop` | drives the Mac app on throwaway data, in a hidden window |
| `mise run phone` | drives the phone app on the emulated phone, also hidden |
| `mise run app` | builds the Mac app. Once opened, it uses your real items |
| `mise run install` | installs the Mac app and the `chill` command |
| `mise run apk` | builds the phone app |
| `mise run release` | publishes both apps on GitHub |

**Neither app ever shows up on your screen while it is tested.** Look at them through screenshots: `mise run phone shot home` and `mise run desktop shot home`. The second needs the Screen Recording permission for your terminal.

What gets a test, and what doesn't, is in "Testing" in [AGENTS.md](../AGENTS.md).

## Install and release

**On the Mac,** `mise run install` puts the app into `/Applications` and the `chill` command into `~/.local/bin`. Quit chill from its icon in the menu bar first. Your items are elsewhere, in `~/.local/share/chill`, and stay.

**For everyone,** `mise run release` checks and builds what is on `main`, and publishes both apps on GitHub under one version, `0.2.` and the number of commits. `mise run release setup` prepares that once: it makes the key that signs the phone app, and asks for a GitHub token.

- **The phone app** is found there by [Obtainium](https://github.com/ImranR98/Obtainium). Without the same key, no phone accepts an update, so keep a copy of it.
- **The Mac app** is `chill-mac.tar.gz`, for Apple silicon, with the `chill` command inside. It has no Apple certificate, which costs $99 a year, so macOS blocks a copy that came through a browser until you allow it. `curl` doesn't mark what it downloads, so the way in the README just works.

## Blood

Blood is pre-alpha, and nothing you remember about it is reliable. Look things up instead:

- `blood guide <topic>` prints short guides: `language`, `effects`, `ownership`, `ffi`, `testing`, `packages`, `ui`, `traps`, `std`.
- `blood map --sig 'std.text.*pad*'` finds functions by name, and `blood show --docs std.sys.run_batch` explains one.
- The `blood` skill explains the language, its errors and its traps. It is an unchanged copy from [Blood's repository](https://github.com/anomalyco/blood/tree/v0.0.22/skills/blood) at the tag of our version, since the newest one describes functions we don't have.
- The `blood-style` skill has our rules and the traps we already hit. They win where the two differ.

The version is `0.0.22`, pinned in `workspace.blood` and `mise.toml`. Upgrade both together, and the `blood` skill with them, in a commit of its own, never on the way to something else. Blood's own packages follow it by themselves with `source: .Blood`: run `blood pkg update`, then look at `pkg/drive/drive.m` and the Android host in `apps/android`, which rely on what pkg/ui does inside.

## Architecture

```
pkg/drive          chill.drive          hides and drives the window of a development build
pkg/core           chill                rules, the format of requests, and the services the outside world provides
pkg/look           chill.look           colours, type and how words fit on a card, for every app
pkg/sqlite         chill.sqlite         `Storage` in a file
pkg/mac            chill.mac            the menu bar icon, notifications, opening at login
pkg/phone          chill.phone          notifications, alarms and the widget on Android, and all our Java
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
tests/rules                             proofs about the core
```

`infra`, `pkg/client` and `apps/server` don't exist yet. That is where they go, and the names the tasks expect.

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
