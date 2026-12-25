# chill: design

What the apps do is in [SPEC.md](SPEC.md). This is how they look and respond. Everything here is a first proposal, to be settled on real screenshots.

## Idea

A sheet of paper with a few lines on it. You open it, write something down or tick something off, and leave.

- **The text is the interface.** No cards, icons next to items, counters, badges, greetings or illustrations.
- **One list, one accent colour.** Overdue is not red and doesn't shout: it is simply at the top.
- **Only what you need now.** Dates appear on items that have one. The date controls appear while you are writing.
- **🧊 is the symbol of the app:** in the menu bar, in the Dock, on the login, and in the panel for the main window. It is the only emoji.
- **Nothing to set up.** The settings are the default reminder time, start at login on the Mac, and log out.

## Look

- Light and dark, following the system, without a setting.
- The system's font. Two sizes: items, and the small text for dates and headings.
- A warm off-white ground with near-black text, and a soft near-black with off-white text. One muted green for what is selected and for the button that saves.
- Space separates things, not lines or boxes.
- Movement only where it explains something. For now there is none.
- Readable at large text sizes, usable with a screen reader, and at least 48 dp for everything you tap.

## The list

```
╭──────────────────────────────╮
│ ● ● ●                ▤  ⚙  ＋ │   archive, settings, new item
│                              │
│ ○ Pay for the internet       │
│   yesterday                  │
│ ○ Call mum                   │
│   today 14:30                │
│                              │
│ Later                        │
│ ○ Water the plants           │
│   Monday · every Monday      │
│                              │
│ No date                      │
│ ○ The wine was Saperavi 2021 │
╰──────────────────────────────╯
```

- The circle finishes an item. Pressing the text opens it in the quick window.
- What is overdue or due today has no heading: it is what the app is for. An empty group isn't shown. An empty list only offers to write something down.
- An item shows about 2 lines, and of a text with several lines the first.
- Archive and settings take the place of the list, and pressing them again, or esc, leads back.
- When something fails, one line above the list says why.

## Writing

One editor adds and changes. On the Mac it is the quick window: floating, without a title bar, in the upper middle of the screen, over any app. On the phone it opens above the keyboard.

```
╭────────────────────────────────────────────────────╮
│ Water the plants                                   │
│                                                    │
│ [No date] [Today] [Tomorrow] [Mon 11 Jan]  Archive │
│                                                    │
│ January 2027      ‹ ›     Time     9:00            │
│ Mo Tu We Th Fr Sa Su      Repeat   Never Day Week… │
│              1  2  3      Every    −  2 weeks  +   │
│ 4  5  6  7  8  9 10       On       Mo Tu We Th …   │
│ …                                                  │
│                                                    │
│ Every 2 weeks on Mon at 9:00 from 11 Jan, then …   │
│                                           [Save ↩] │
╰────────────────────────────────────────────────────╯
```

- It opens small, with only the text and the days, on "No date". Type, press ↩, done. "More…" adds the calendar, the time and the repeat.
- A repeat starts from the day you picked: every week on that weekday, every month on that date, the last day, or a weekday such as the second Tuesday.
- One plain sentence at the bottom says what will happen, or what is wrong.
- "Archive" is only there when you change an item.
- It closes when you save, press esc or click elsewhere. What you wrote is still there the next time, until you save it or log out.
- The field has one line, and shows a line break as ⏎.

| Key | On the Mac |
|---|---|
| ↩ | save and close |
| ⇧↩ | line break |
| ⌘1 ⌘2 ⌘3 ⌘4 | no date, today, tomorrow, the calendar |
| arrows | move through the days, once you are in the calendar |
| ⇥ | from one control to the next |
| esc | close |
| ⌘N ⌘, | new item, settings, in every window |

## Menu bar

A 🧊, without a number. Clicking it opens a panel in the system's own material. **There is nothing to type in it.** One strong button, a quiet box, and plain commands:

```
╭──────────────────────────╮
│ [       New item       ] │   opens the quick window
│ ╭──────────────────────╮ │
│ │ ○ Pay for…  yesterday│ │
│ │ ○ Call mum      14:30│ │
│ │ ○ The wine was Sap…  │ │
│ ╰──────────────────────╯ │
│ 🧊                    ⌘O │   opens the main window
│ Settings              ⌘, │
│ Quit                  ⌘Q │
╰──────────────────────────╯
```

The circle finishes the item, the text opens it. Without items there is no box. When you are logged out, the button says "Continue with Google".

## Notifications

The text of the item, and "Done". No app slogan, no "Reminder:", no emoji. The normal system sound, which you can turn off in the system's settings.

## Archive

One line per item, the last one archived first. Each can be brought back or deleted, and deleting asks once, because nothing undoes it.
