# chill

A minimal, distraction-free app for tasks, reminders and pieces of text you don't want to forget. A phone app, a Mac app and a CLI for agents, all showing the same list from one server on Cloudflare, in [Blood](https://github.com/anomalyco/blood).

What it does is in `docs/SPEC.md`, and what comes next in `docs/ROADMAP.md`. Read both before writing code, and if the code has to differ, change them in the same commit.

`../kasa-blood` is the user's other app in Blood. Look there for working examples (settings, SQLite, a sandbox, end-to-end tests), but it is read-only and its looks are not the model here.

## Design

Calm, minimal, nothing that asks for attention. When in doubt, leave it out: every element, colour, movement, setting and notification has to earn its place. The details are in `docs/DESIGN.md`.

## Development

**Read `docs/DEVELOPMENT.md` before you write or build anything.** It has the tasks, how to look things up in Blood, and the architecture with its rules. They hold for you too. The one thing to know here: outside a shell with mise, prefix a command with `mise exec --`, such as `mise exec -- blood check`.

`README.md` is for people who have never seen chill: what it is, how it looks, how to get it. Nothing about development goes there.

## Testing

**Few tests, and only for what would really hurt.** This is the user's rule and overrides Blood's guides, its `new` templates and any general testing skill. A pile of tests written by an AI is worth less than none: nobody reads them, and they slow down every change.

1. **New features are tested by using the app.** Click, type and look, on the built app: `mise run desktop` with the `verify-desktop` skill, `mise run phone` with `verify-phone`, and the CLI in a throwaway folder. A change to something visible isn't done until you have looked at it. This leaves no test behind.
2. **A written test only guards against something severe:** losing or changing what the user wrote, a reminder that doesn't come, showing one person's items to another, or a development build that touches real data. Before writing one, name the harm it prevents in a sentence. If that sentence is weak, don't write it. Wording, layout, order, limits, error texts and arguments get none.
3. **Where a rule has more cases than anyone can list, let Blood prove it instead of adding examples.** `requires` and `ensures` on the function, a type with a rule, `verify.property` for "always true", and a `verify.Model` for things that happen at once, such as two devices asking to remind. One of those replaces a page of examples. The same bar applies: only for severe harm.

- When you touch a test, ask whether it still earns its place, and delete it if not. Never add one for coverage, for a bug that can't come back, or because a feature is new.
- Tests live only under `tests/`: `tests/apps` runs the built programs, `tests/rules` holds the proofs, which may call the core.
- Always use `mise run test`, which builds every program first. `blood test` alone would test an old build or none.

**Never get in the user's way,** not even for one test. They work and watch videos on this Mac while you test. The emulator runs without a window or sound, and a window of ours opens only through `mise run desktop`, which keeps it under the wallpaper. Never open the app, the emulator or Android Studio in any other way, and never take the keyboard, mouse, clipboard or browser.

**Never touch real data or a real phone.** Development builds only talk to a server on this Mac. Never deploy unless the user asks: no `thermite apply` or `destroy`, no `wrangler deploy`, no `mise run release`, and no `mise run install`, which replaces the app they use. Never open what `mise run app` builds: it reads their real items. Development builds use only throwaway data, in the folder `CHILL_SANDBOX` names, and must refuse to run without it. Installed builds never read a `CHILL_*` variable. The Android app has no such build: everything on the emulated phone is throwaway data. Use `mise run phone adb`, never plain `adb`, which could reach the user's own phone.

## Commits

- Commit without asking, straight to `main`, and push after every commit.
- Each commit is one complete increment: it builds, passes `mise run check`, and leaves an app you could install and use.
- Write messages with the `gitmoji-commit` skill.
- **Never use `gh` in this repo.** It is signed in to the user's work account. Plain `git` over SSH uses the personal one, so keep `origin` on its SSH URL. Don't change git or `gh` accounts.

## Skills

| Skill | Use it when |
|---|---|
| `blood` | writing or reviewing any Blood: the language, by its makers. Where it differs from `blood-style` or this file, ours win, above all on tests |
| `blood-style` | the same, and the C and Java next to it: our rules |
| `build-android` | creating or changing `apps/android`, its manifest, Java or build |
| `verify-phone` | anything visible in the Android app may have changed |
| `verify-desktop` | anything visible in the macOS app may have changed |
| `gitmoji-commit` | committing |
