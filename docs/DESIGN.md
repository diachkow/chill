# chill: design

What the apps do is in [SPEC.md](SPEC.md). This is how they look and respond. **The look below is what is built, and it is being replaced** by one of two proposals: `sketches/4-final.html`, folders with one colour each, or `sketches/5-final.html`, a stack of cards where only what is due is blue. `sketches/6-android.html` is the second one on the phone. The numbered pages before them show how they came about. No serif in the new one.

## Idea

**The ice cube is time.** What is due now is solid ice, what comes later is thin, and what has no date is only an outline. Finishing an item melts its cube.

- **Nearness is size.** What is due is set large, the rest is smaller. That is all the ordering and emphasis there is: no red, no badges, no counters.
- **What you wrote is in a serif, what the app says is in the system's font.** So your words stand out without a box around them.
- **One field of ice per window,** from edge to edge. It is always the one thing to do there: write something down, save, log in.
- **Choices are words.** The chosen one is in full ink over a bar of ice. No pills, no boxes, no filled buttons.
- **Flat.** One ground, one ink, one ice. No gradients, no shadows, no glass. Space separates things, not lines.
- **🧊 is the symbol of the app:** in the menu bar, in the Dock, on the login, and in the panel for the main window. It is the only emoji.

When something new needs a place, look for it among these first. A second accent, a card, a filled button or a third typeface means that something else is wrong.

## Look

The colours are in `apps/desktop/palette.blood`, by role. Light and dark follow the system, without a setting.

| | Light | Dark | For |
|---|---|---|---|
| ground | `#f5f8fa` | `#121518` | everything stands on it |
| ink | `#14212b` | `#e9eff3` | your words, and what is chosen |
| quiet | `#566570` | `#97a3ad` | what can wait. Always readable |
| ice | `#7cbce2` | `#9accea` | cubes that are due, the chosen day, the bar under a word |
| thin ice | `#cde5f3` | `#34586f` | cubes that have time |
| field | `#c3e0f1` | `#21475e` | the one thing to do |
| accent | `#24688f` | `#9accea` | ice that has to be read: today, the ring of the keyboard |
| danger | `#a93226` | `#f0958a` | what can't be undone, and what went wrong |

- **Type:** New York, Apple's serif, at 32 for a title, 28 while you write, 20 for what is due and 16 for the rest. The system's font at 15 for choices and 13 for notes. Both know Ukrainian. The phone needs another serif, since New York is only for Apple's devices.
- **One margin** of 24 points. Titles, cubes, words and numbers all begin on it. A row under the mouse is coloured from edge to edge.
- **A cube** is 18 points, with a darker lower edge, and light on it if it is due.
- **Movement:** a cube takes 0.4 seconds to melt, while the words fade. It is already saved by then. With Reduce Motion it is gone at once. Nothing else moves.
- Everything works from the keyboard, with a ring in the accent, and with a screen reader.

## The list

```
╭──────────────────────────────╮
│ ● ● ●                    ▤ ⚙ │   archive, settings
│                              │
│ Tuesday  5 January           │   32
│                              │
│ ■ Pay for the internet       │   20
│   Yesterday                  │
│ ■ Call mum                   │
│   14:30                      │
│                              │
│ Later                        │
│ ▨ Water the plants  ↻ Monday │   16
│                              │
│ Any time                     │
│ □ The wine was Saperavi 2021 │
│                              │
│██ Write something down ██ ⌘N █│   the field of ice
╰──────────────────────────────╯
```

- The cube finishes an item. Pressing the text opens it in the quick window.
- The title is the day, so what is due today says only its time, and what is overdue says since when.
- What is due shows up to 3 lines, the rest one. Of a text with several lines, it is the first.
- An empty group isn't shown. A day without anything due says "Nothing to do today".
- Archive and settings take the place of the list, and pressing them again, or esc, leads back.
- When something fails, one line under the title says why.

## Writing

One editor adds and changes. On the Mac it is the quick window: floating, without a title bar, in the upper middle of the screen, over any app. On the phone it opens above the keyboard.

```
╭────────────────────────────────────────────────────╮
│ Water the plants                                   │   28
│                                                    │
│ Any time   Today   Tomorrow   Mon 11 Jan   Archive │
│                               ▔▔▔▔▔▔▔▔▔▔           │
│ January 2027      ‹ ›     At       9:00            │
│ Mo Tu We Th Fr Sa Su      Repeat   Never Day Week… │
│              1  2  3      Every    − +  2 weeks    │
│ 4  5  6  7  8  9 10       On       Mo Tu We Th …   │
│ ■  12 13 …                         ▔▔              │
│                                                    │
│██ Every 2 weeks on Mon at 9:00 from 11 Jan, then… ↩│
╰────────────────────────────────────────────────────╯
```

- It opens small, with only the text and the days, on "Any time". Type, press ↩, done. "Another day" adds the calendar, the time and the repeat.
- **The field of ice says what will happen,** and pressing it does it. If it can't, it says why.
- A repeat starts from the day you picked: every week on that weekday, every month on that date, the last day, or a weekday such as the second Tuesday.
- "Archive" is only there when you change an item.
- It closes when you save, press esc or click elsewhere. What you wrote is still there the next time, until you save it or log out.
- The text has one line, and shows a line break as ⏎.

| Key | On the Mac |
|---|---|
| ↩ | save and close |
| ⇧↩ | line break |
| ⌘1 ⌘2 ⌘3 ⌘4 | any time, today, tomorrow, the calendar |
| arrows | move through the days, once you are in the calendar |
| ⇥ | from one control to the next |
| esc | close |
| ⌘N ⌘, | new item, settings, in every window |

## Menu bar

A 🧊, without a number. Clicking it opens a panel. **There is nothing to type in it.** The field of ice is at the top, where the mouse already is:

```
╭──────────────────────────╮
│██ Write something down ⌘N│   opens the quick window
│                          │
│ ■ Pay for the…  Yesterday│
│ ■ Call mum          14:30│
│ □ The wine was Saperavi… │
│                          │
│ 🧊                    ⌘O │   opens the main window
│ Settings              ⌘, │
│ Quit                  ⌘Q │
╰──────────────────────────╯
```

When you are logged out, the field says "Continue with Google".

## Archive and settings

- **Archive:** one quiet line per item, the last one archived first. Each can be brought back or deleted, and deleting asks once, because nothing undoes it.
- **Settings:** when to remind you, whether to open at login, and logging out. Each is a small question with its answer below.
- **Login:** one large 🧊 and the field of ice.

## Notifications

The text of the item, and "Done". No app slogan, no "Reminder:", no emoji. The normal system sound, which you can turn off in the system's settings.
