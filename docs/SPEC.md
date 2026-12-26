# chill: spec

## What we're building and why

Google Tasks, TickTick, Todoist and Tasks.org all do more than is wanted here, and show it. chill keeps short pieces of text you don't want to forget, and reminds you of the ones that need it. That is all it does.

There is a phone app, a Mac app and a command line for agents. All three show the same list, which lives on a server.

**So far there is no server:** the Mac app and the CLI share a file on one Mac, and the phone has a list of its own. Nobody has an account. What needs a server says so below. The order of things is in [ROADMAP.md](ROADMAP.md).

**In the first version**

- Android app, macOS app with a menu bar icon and a quick window, and a CLI
- Items: a piece of plain text, with a reminder or without
- Reminders on a date or on a repeating schedule, which come back every day until you are done
- Google login. Anyone can log in, and sees only their own items
- Or no account at all: then everything stays on that one device
- A server on Cloudflare, written in Blood

**Not in the first version:** see "Later" in [ROADMAP.md](ROADMAP.md). The main ones are working offline and instant changes on a closed phone.

How it looks is in [DESIGN.md](DESIGN.md).

## Items

An item is plain text of up to 10 000 characters, on one line or several. It has no title, tags, folder, priority or attachments. An account holds up to 1 000 active items.

An item is either **active** or in the **archive**.

| | What happens |
|---|---|
| **Done** | It moves to the archive. If it repeats, it stays, and its date moves to the next one |
| **Tomorrow** | Its date becomes tomorrow, and its time stays. If it repeats, only this once: the schedule goes on as planned |
| **Archive** | It moves to the archive, even if it repeats. This is how you stop a repeating item |
| **Restore** | It comes back from the archive as it was, with its reminder |
| **On top** | Pressing a card behind puts it first, everywhere, until you are done with it, put it off or press another one. There is only one. A new date after today also ends it |
| **Later** | In the apps, for an item that isn't due yet: it goes behind all others for the rest of the day. Its date stays. Without a date, it also stays behind the others like it after that |
| **Undo** | For 5 seconds, the apps can take back Done, Tomorrow and Later. The item is as it was before, and a repeating one is on its old date again |
| **Delete** | It is gone for good. The apps offer it only in the archive, the CLI for any item |

If two devices change the same item, the later change wins.

### Order

There is one, for the window, the phone, the menu bar, the widget and the CLI. The first of these that fits an item says where it goes:

1. **You put it on top**
2. **It has its time now:** it is due, has a time of its own, and that is less than an hour away or was earlier today. The one whose hour began last
3. **It is due:** missed in the last seven days, the oldest first, and then today's
4. **It was missed longer ago.** It still reminds you every day, but no longer hides what is for today
5. **It comes in the next seven days,** the nearest first
6. **It has no date.** The newest first, then those you put off with Later, the last one at the end
7. **It is further away,** the nearest first

What you sent back with Later today stands behind all of these, unless it is due.

The menu bar and the widget show only the first item. No text is read, and nothing is counted or learned, so you can always tell why an item is first. [sketches/top-card.html](sketches/top-card.html) lets you try this order and the ones that weren't chosen.

## Reminders

An item has no reminder, or a date. The date can have a time, and it can repeat.

**The one rule: from its date on, an item reminds you once a day until you are done.** So "on 5 January" and "every day from 5 January until it's finished" are the same thing, and there is only one way to set it.

| You want | You set | It reminds you |
|---|---|---|
| to be told on a day | 5 January | on 5 January, then daily until done |
| to be told at a time | 5 January, 14:30 | on 5 January at 14:30, then daily at 14:30 until done |
| to be nagged | today | today, then daily until done |
| a schedule | every Monday | on Monday, then daily until done. Then the next Monday |

- **Without a time** it reminds you at 9:00, which you can change in the settings. The setting belongs to the account, so all devices share it.
- **Times are local.** 9:00 is 9:00 wherever the device is.
- **A missed repeat doesn't pile up.** The item stays one overdue item. Done moves it to the first scheduled day after today.
- **Done before its date** skips that one, and moves to the next.
- If a date and time have already passed when you save, the first reminder comes the next day.

### Repeating

- every N days
- every N weeks, on one or more days of the week
- every N months, on a day of the month, on the last day, or on a weekday such as the second Tuesday
- every N years, on a date

A month without that day uses its last one: the 31st becomes 30 April, and 29 February becomes 28 February.

### One device reminds you

A reminder appears on one device. Before showing it, a device asks the server, and only the first to ask gets a yes.

- **The Mac asks at once,** but only if it is unlocked and you used it in the last 5 minutes. Otherwise it waits until you do.
- **The phone asks 30 seconds later,** so it reminds you whenever the Mac didn't.
- **If the phone can't reach the server, it reminds you anyway.** Twice is better than never.
- The answer includes the item as it is now, so nothing finished or moved in the meantime is shown.
- **A device that may not show notifications never asks,** so it can't take a reminder away from another one.

The notification shows the text and one button, Done. Tapping it opens the item. If the item is finished elsewhere, the notification disappears when that device next hears of it.

## Staying in sync

| | When it shows a change made elsewhere |
|---|---|
| Mac app | at once: it stays connected |
| Phone, app open | within about 3 seconds: it keeps asking |
| Phone, app closed | after 15 minutes or more. Android decides, and waits longer while the phone lies unused |
| CLI | each command asks the server |

So a reminder you set on the Mac for the next few minutes may reach the phone late. That is accepted for now.

**Everything needs a connection.** Without one, the apps say so, keep what is already on the screen, and refuse changes. Text you typed is never lost: it stays in the field until it is saved. The phone keeps a copy of coming reminders, only so that they still appear.

## Login

"Continue with Google" opens the browser, and then returns to the app. chill asks Google only for who you are, not for access to anything. You stay logged in until you log out.

**Without an account,** the items stay in a file on that device, and the server is never asked. Two devices without an account know nothing of each other. You can log in later in the settings, and the items you have move to the account. They are removed from the device's own file only once the server has all of them.

The server can read the items of an account. They are encrypted on the way and by Cloudflare on disk, but not end to end.

## CLI

For agents on this Mac, and for testing the rules.

```
chill login | logout
chill list                       active items, in the order above
chill add <text> [when]          prints the new item's id
chill edit <id> [text] [when]
chill done <id>
chill tomorrow <id>              puts it off
chill top <id>                   puts it first, until it is done or another one is
chill later <id>                 behind all others for today
chill archive [<id>]             without an id, lists the archive
chill restore <id>
chill delete <id>                gone for good, without asking
chill remind                     shows what should remind you now, and counts as the reminder
chill settings [--remind-at 8:30]

when:  --on 2027-01-05  --at 14:30  --no-reminder
       --every "3 days" | never
       --every "week on mon,thu"
       --every "month on 1" | "month on last" | "2 months on second tue"
       --every "year on 02-29"
```

- `--json` on any command prints JSON, errors included.
- `add` and `edit` read the text from stdin when it is `-`.
- `--every` without `--on` starts on the first day that fits, today included. `--at` alone means today.
- A refusal prints one message to stderr, starting with `chill: `, and exits with 1. A command that makes no sense exits with 2.

## Mac app

- A normal window with the list, the archive and the settings
- A menu bar icon. Clicking it shows the most important item and a button for a new one
- A quick window for adding, which floats over whatever you are doing, as Raycast does
- `chill://add` opens the quick window. In Raycast, that is a Quicklink with a hotkey, so no extension is needed
- It starts at login if you want, and then shows only the icon. Closing the window or quitting from it leaves the icon running. Without that, the Mac can't remind you. Quit in the icon's panel ends it for good
- Changes made by the CLI show up within 2 seconds

## Phone app

- The list, a sheet to write on, the archive and the settings, all as on the Mac
- **Android wakes chill for each reminder,** also when it is closed, after a restart, and while the phone sleeps. It is an exact alarm for the next one, set again after every change
- If chill can't read its items when it is woken, such as with a full disk, it tries again 15 minutes later. A reminder may come late, but not never
- The first time you save an item with a date, Android asks whether chill may notify you. If you refuse, the settings say so, and lead to where you can change it
- An unsaved text survives Android ending the app in the background, but not you swiping it away
- **A widget** for the home screen shows the item that matters most, the first of the order above, as the menu bar does on the Mac. Tapping it opens the app. It changes with every change in the app, an hour before an item has its time, and at midnight
- Your items are left out of Google's backups, since "everything stays on this phone". So without an account, a lost phone means lost items
- Android 9 or later, on 64-bit phones

## How it works

```
apps/android ── Java's HTTPS ────┐
apps/desktop ── macOS's HTTPS ───┼──▶ Worker ──▶ one Durable Object per account
apps/cli ────── macOS's HTTPS ───┘    host.mjs     Blood (WebAssembly) + its own SQLite
```

**The server applies every rule.** Nothing works offline, so a client only shows items and sends what you did. The rules exist once, in `pkg/core`.

### Contracts

```blood
/// Everything the apps can do with the items of whoever uses them.
pub shareable service Items {
    fn version() -> u64;                       // grows with every change, so asking again is cheap
    fn current() -> Current;                   // that version, the active items and the settings
    fn archive() -> Vec<Item>;
    fn add(draft: Draft, now: Moment) -> Item;
    fn act(id: u64, deed: Deed, now: Moment) -> Item;    // change, finish, put off, put last, put first, put away, restore, delete, undo
    fn claim(id: u64, now: Moment) -> Option<Item>;      // "may I remind?"
    fn save_settings(settings: Settings);
}
pub shareable service Auth { fn user() -> Option<User>; fn enter() -> User; fn leave(); }
pub shareable service Storage { ... }          // rows, without any rules
pub shareable service Notices { fn are_seen() -> bool; fn show(item: Item); fn keep_only(ids: Vec<u64>); }
```

All but `Notices` can fail with `Problem`. These are the places where an implementation can be swapped.

**An app sees only `Items` and `Auth`,** and can't tell from them where the items are. Nothing there takes a user: `Auth` says who it is, once, and everything behind `Items` is about that one. On this Mac without an account that is `User {}`, without an email. With a server, the session says it, and the server picks the database.

| Service | Now, on one device | With the server |
|---|---|---|
| `Items` | `Items.Local`: the rules, on `Storage` | in the apps, a layer that sends each call as a request. On the server, `Items.Local` again |
| `Storage` | `chill.sqlite.Sqlite`: a file | on the server, the SQLite of the Durable Object |
| `Auth` | `chill.local.NoAccount`: one user, without an email | the browser and Google |
| `Notices` | macOS, Android, or printed by the CLI | the same |

| Request | |
|---|---|
| `GET /v1/version` | a number that grows with every change. What the open phone app asks for |
| `GET /v1/items` | that version, all active items and the settings |
| `POST /v1/items`, `PUT /v1/items/{id}` | add, change |
| `POST /v1/items/{id}/done`, `/tomorrow`, `/later`, `/top`, `/archive`, `/restore`, `/undo` | the first three send the device's date, since the server doesn't know where you are |
| `POST /v1/items/{id}/claim` | "may I remind?", with the device's date and time. Yes, once per item and day |
| `GET /v1/archive` | the archive |
| `DELETE /v1/items/{id}` | delete for good, archived or not |
| `PUT /v1/settings` | the default time |
| `GET /v1/live` | WebSocket. It says `changed`, and the client then asks for the items |
| `/login`, `/login/google`, `POST /v1/session`, `DELETE /v1/session` | below |

Changing an item's reminder allows it to remind again that day.

### Server in Blood

Tried in a scratch folder on 25 December 2026, with Blood 0.0.22 and Cloudflare's local runtime: Blood read a request, stored it in SQLite, answered, and told an open WebSocket. The data survived a restart. The whole upload is 34 KB compressed. **It hasn't run on Cloudflare itself yet.**

- **About 50 lines of JavaScript stay,** in `apps/server/host.mjs`. A Durable Object has to be a JavaScript class, in whatever language the rest is. It passes requests in and SQL out, and decides nothing.
- Blood calls SQL directly, because a Durable Object's SQL is synchronous. The one request the server makes itself, to Google, isn't, so the host makes it and passes in the answer.
- Build: `blood build … --target wasm32-unknown-unknown --emit cdylib --release`, with `BLOOD_CC` and `BLOOD_WASM_LD` set to `clang` and `wasm-ld` from the Android NDK that `mise run setup` installs. The package needs `ld_flags: ["--allow-undefined", "--export-memory"]`.
- The Mac's WebSocket uses Cloudflare's hibernation, so an idle connection costs nothing. For one person, all of this should stay within the free plan. Past its daily limits, requests fail until midnight UTC instead of costing money.

If Blood turns out to be a real problem there, the server moves to Rust, behind the same requests.

### Deploying

[Thermite](https://github.com/anomalyco/thermite) describes everything on Cloudflare in `infra/thermite.js`, shows what will change, and applies it. Wrangler only runs the server on this Mac, for tests.

Tried on 25 December 2026 with Thermite 0.0.7 against the fake Cloudflare it comes with: deploying, deploying again with nothing to do, an update, and a refused destroy. **Not yet against Cloudflare itself.**

- **`workers.Worker`, `Version` and `Deployment`,** not the simpler `workers.Script`, which can't create a Durable Object class. `Version` can: `exports: { Account: { type: "durable-object", storage: "sqlite" } }`.
- **No binding for the Durable Object.** Cloudflare refuses one before the class exists, so a first deploy would take two rounds. The host uses `ctx.exports.Account` instead, which needs none and works in the local runtime.
- **The Worker is `protect: true`,** because deleting it deletes everyone's items. Thermite then refuses to.
- `Version` takes its files as base64 text, and a Thermite program can't read files. So the deploy task writes them into `infra/modules.js`, which is not in git.
- **Google's client secret** goes from `thermite secret set` into Cloudflare's Secrets Store, since `Version` accepts no secrets. The store is a beta, and an account can have only one: if yours has one already, we adopt it.
- **Thermite's own records** stay on this Mac, in `infra/.thermite`, which is not in git. If they get lost, nothing on Cloudflare breaks, but each part has to be adopted again. Keeping them in Cloudflare's R2 is possible later.
- The Cloudflare plugin is pinned to a version in `infra/thermite.lock`, which is in git.

If something here fails on the real Cloudflare, the fallback is `wrangler deploy` with the same files.

### Security

- **No connection uses Blood's own TLS,** which is unaudited. The clients use what macOS and Android have, and Cloudflare handles the server's side.
- **Login:** the app makes a secret and opens `/login` with its hash. After Google, the server sends the browser to `chill://login` in the apps, or to `http://127.0.0.1:<port>` in the CLI, with a code that works once, for a minute, and only together with that secret.
- **The session token** is random. The server keeps only its hash. The Mac app and the CLI keep it in the Keychain, the phone in the app's private storage, left out of backups.
- **An account** is `google:` and Google's permanent id for you, not the email, which can change. Each has its own database, so one account's requests can't reach another's items.
- The server checks every size, date and rule itself. Clients are not trusted.

### Packages

```
pkg/core       chill            items, repeating, what is due, the format of requests
pkg/look       chill.look       colours, type and how words fit on a card, for every app
pkg/sqlite     chill.sqlite     `Storage` in a file
pkg/mac        chill.mac        the menu bar icon, notifications, opening at login
pkg/local      chill.local      what stands in for the server until there is one: a user without an account, the folder
pkg/client     chill.client     talks to the server from a Mac: HTTPS, live changes, Keychain
apps/server    chill_server     the core on Cloudflare, and host.mjs
infra                           what runs on Cloudflare, for Thermite
apps/cli       chill_cli
pkg/phone      chill.phone      notifications, alarms and the widget on Android, and all our Java
apps/android   chill_android    has its own connection, since only Java has HTTPS there
apps/desktop   chill_desktop
```

### Testing

Features are tested by using the built apps, and only severe harm gets a written test: see "Testing" in [AGENTS.md](../AGENTS.md). Those run the built CLI, on data in a temporary folder. Once there is a server, they run it against the real one, in Cloudflare's local runtime. A small stand-in for Google answers the login, so no test skips it. Development builds only ever talk to a server on this Mac.

## Accepted for now

- No connection, no changes.
- A closed phone learns of changes late.
- Everyone who logs in shares your free plan. If strangers use up a day's limit, it stops for you too.
- Blood and Thermite are both very young, and their versions break things. The server has the only copy of the items, but Cloudflare can take a database back to any moment of the last 30 days. We try that in step 5 of the roadmap, before real use.
