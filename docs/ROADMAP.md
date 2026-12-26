# chill: roadmap

What each step builds is described in [SPEC.md](SPEC.md) and [DESIGN.md](DESIGN.md). Every step ends with something that works and has been tried out.

## First version

### 0. Find out what could still change the plan

- [x] A server in Blood on Cloudflare's local runtime
- [x] Describing it in Thermite, against its fake Cloudflare
- [ ] Upgrade Blood to 0.0.23, in a commit of its own. It moves its cache and packages out of `.blood/`, which `mise-tasks/apk` relies on
- [x] On the emulated phone: typing with the keyboard open, saving data, and reminders while the app is closed
- [x] On the Mac: a menu bar icon, a floating window, a notification with a button, and `chill://` links

*Done when each has worked once, or the spec says what we do instead.*

### 1. Version 0.1: on this Mac only

- [x] The rules and the CLI, on a file
- [x] The window: login, the list, adding, changing, the archive, settings
- [x] The menu bar icon with its panel, and the quick window
- [x] An app you can install: `mise run install`
- [x] The new look, as in `sketches/mac.html`
- [x] "Use without an account" in place of the login that only pretends. The Google button comes with step 4, when it works
- [ ] To check on the installed app, since a test may not show anything on your screen: the icon and where the panel opens, notifications and their Done button, `chill://add` from Raycast, opening at login

Storage, login and everything else from outside are services, so that the next steps replace them without touching the app.

### 2. Android, on its own

- [x] The app as in `sketches/android.html`, without an account: login, the stack, writing, the calendar, archive, settings
- [x] Reminders with Done, also when the app is closed, after a restart, in deep sleep, after a change of clock or time zone
- [x] Tried on the emulated phone: small screen, large text, dark, long texts, Android ending the app while you write
- [x] A widget with the front card
- [x] One order for everything, which knows what you put on top, what has its time, and what you have let lie
- [x] A signing key of its own, before the app goes on your phone, and a safe copy of it: `mise run release setup`. If it gets lost, you have to uninstall the app to update it, and lose its items
- [x] Getting each new version onto your phone by itself: `mise run release` puts it on GitHub, where [Obtainium](https://github.com/ImranR98/Obtainium) on the phone looks for it
- [ ] On your phone: how it feels, and whether its battery saver stops reminders

**Needs you:** your phone, and a safe place for the key.

### 3. The server

- [ ] `apps/server`: the same rules, on Cloudflare's local runtime
- [ ] A layer for `Items` that asks it, and live changes in the Mac app. On the phone, HTTPS through Java
- [ ] The tests run against it

### 4. Login

- [ ] Login with Google, sessions, logout, for the CLI first
- [ ] Proof that one account can't reach another's items
- [ ] Moving the items of a device into an account, without losing or doubling any, also if the connection breaks halfway

### 5. On Cloudflare

- [ ] `infra` with Thermite, pinned in `mise.toml`, and a task that shows the plan and then deploys. It runs only when you ask for it
- [ ] Deploy twice with items in between: they have to survive an update
- [ ] Limits on how often one account or address can ask
- [ ] Try bringing back an earlier state of the data

*Done when you and your agents use the CLI for real.*

**Needs you:** a Cloudflare account with an API token, and a Google Cloud project with a login client.

## Later

In no particular order, and none of it promised.

- **Working offline,** with changes sent later. The biggest one: rules would run on the devices too, and changes could conflict
- **Instant changes on a closed phone,** through Google's push service
- Login with something other than Google, and joining two logins into one account
- Deleting your account and exporting your items. Worth doing before you tell others about chill
- Search
- Typing dates, such as "tomorrow 9:00"
- "Later today" on a notification
- Sharing text to chill from other Android apps
- Web and Windows
- End-to-end encryption
