# chill: design

What the apps do is in [SPEC.md](SPEC.md). This is how they look and respond. Everything here is a first proposal, to be settled on real screenshots.

## Idea

A sheet of paper with a few lines on it. You open it, write something down or tick something off, and leave.

- **The text is the interface.** No cards, icons next to items, counters, badges, greetings or illustrations.
- **One list, one accent colour.** Overdue is not red and doesn't shout: it is simply at the top.
- **Only what you need now.** Dates appear on items that have one. The date controls appear while you are writing.
- **Nothing to set up.** The settings are the default reminder time, start at login on the Mac, and log out.

## Look

- Light and dark, following the system, without a setting.
- The system's font. Two sizes: items, and the small text for dates and headings.
- A warm off-white ground with near-black text, and a soft near-black with off-white text. One muted green for what is selected and for the button that saves.
- Space separates things, not lines or boxes.
- Movement only where it explains something: a finished item fades, and the list closes up. With reduced motion, neither.
- Readable at large text sizes, usable with a screen reader, and at least 48 dp for everything you tap.

## The list

```
╭──────────────────────────────╮
│ chill                      ⋯ │   ⋯  Archive, Settings
│                              │
│ ○ Pay for the internet       │
│   yesterday                  │
│ ○ Call mum                   │
│   today 14:30                │
│                              │
│ Later                        │
│ ○ Water the plants           │
│   Monday · every week        │
│                              │
│ No date                      │
│ ○ The wine was Saperavi 2021 │
│                              │
│ ╭──────────────────────────╮ │
│ │ Write something…         │ │
│ ╰──────────────────────────╯ │
╰──────────────────────────────╯
```

- The circle finishes an item. Tapping the text opens it.
- What is overdue or due today has no heading: it is what the app is for. An empty group isn't shown, and an empty list is just the field.
- An item shows its first 2 lines.
- The Mac window is the same list with the same field, and works fully from the keyboard.
- Without a connection, one quiet line at the top says so.

## Writing

The same editor is used to add and to change, on both devices. On the phone it opens above the keyboard. On the Mac it is the quick window: floating, without a title bar, in the upper middle of the screen, over any app.

```
╭────────────────────────────────────────────────────╮
│ Water the plants                                   │
│                                                    │
│ No date   Today   Tomorrow   [ Mon 4 Jan ]         │
│                                                    │
│ ‹  January 2027  ›           Time    9:00          │
│ Mo Tu We Th Fr Sa Su         Repeat  every week    │
│              1  2  3                 on Mon        │
│ [4] 5  6  7  8  9 10                               │
│ 11 12 13 …                                         │
│                                             Save ↩ │
╰────────────────────────────────────────────────────╯
```

- It opens with only the text and the row of dates, on "No date". Type, press ↩, done. Picking a date shows the calendar, time and repeat.
- Repeat offers: never, every day, every week, every month, every year, and "custom" for the rest. The first four take the day from the date you picked.
- Below, one plain sentence says what will happen: "Mondays at 9:00, then daily until done".
- When changing an item, there is also "Archive".

| Key | On the Mac |
|---|---|
| ↩ | save and close |
| ⇧↩ | new line |
| ⇥ | from the text to the dates, the time and the repeat |
| arrows | move through the dates |
| esc | close. The text is still there the next time you open it |

## Menu bar

A small one-colour icon, without a number.

```
╭──────────────────────────╮
│ ○ Pay for the internet   │
│ ○ Call mum         14:30 │
│ ○ The wine was Saperav…  │
│ ──────────────────────── │
│ Add…                     │
│ Open chill               │
│ Quit                     │
╰──────────────────────────╯
```

The circle finishes the item, the text opens it. With nothing to show, only the lower part is there.

## Notifications

The text of the item, and "Done". No app slogan, no "Reminder:", no emoji. The normal system sound, which you can turn off in the system's settings.

## Archive

The same list, newest first. An item offers "Restore" and "Delete", and "Delete" asks once, because nothing brings it back.
