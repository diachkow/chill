# chill: design

What the apps do is in [SPEC.md](SPEC.md). This is how they look and respond. **The look is in two pages you can click through,** and this file says why it is like that:

- [sketches/mac.html](sketches/mac.html): the window, the menu bar and the quick window
- [sketches/android.html](sketches/android.html): the phone

Open them in a browser on this Mac. Where an app and its page differ, the page is right, unless this file says otherwise. `sketches/archive` has the ideas that were not chosen. Don't build from it.

## Idea

**A stack of cards, with what matters now in front.** One item is large and close. The others stand behind it, each with its name and its time in sight. Finish the front one, and the next takes its place.

- **Blue is due, and only that.** The front card is the deepest blue, and every one behind it is paler. So you see how much there is to do before you read a word. What can wait is white, grey or black. When nothing is due, there is no blue card at all.
- **Further away is narrower and paler.** Never smaller text: names and times stay in straight columns, all the way up.
- **Cards are only for your items.** Settings and login use the usual controls of the system, and look like them: a switch, a field, a button. Nothing there is a card.
- **Late is not an alarm.** No red, no badge, no counter. It says "Since yesterday".
- **No serif.** One typeface, the system's.

When something new needs a place, look for it among these first. Another colour, a second size of card or a new kind of button means that something else is wrong.

## Look

The colours are in `pkg/look/palette.blood`, by role. Light and dark follow the system, without a setting.

| | Light | Dark | For |
|---|---|---|---|
| ground | `#e6e7e9` | `#101112` | the window |
| ink, quiet | `#17181a`, `#5a5d62` | `#f1f2f3`, `#9b9ea3` | words, and words that can wait |
| due | `#1a5bab`, then `#8fb9e8` to `#e4eefa` | `#86baf5`, then `#27568c` to `#152b45` | cards that are due, front to back |
| waits | `#17181a`, then `#ffffff` to `#e6e7e9` | `#f1f2f3`, then `#303236` to `#141516` | the others, front to back |
| danger | `#b3261a` | `#ff8573` | deleting for good, and what went wrong |

- **Type:** 46 for the front card, 32 while you write, 27 in the menu bar, 15.5 for the cards behind. A long text on the front card gets smaller, and shows up to six lines.
- **The stack:** 18 points from the edge of the window. The cards behind are 7.5, 13, 17, 20, 22 and 23 points narrower on each side. Each shows 42 points of itself. All words begin on one line, 31 points inside the front card.
- **The quick window looks the same by day and by night:** dark around, light where you write. Blue is only an accent there: the caret, the chosen day, and ↩.
- **Movement:** on the phone, a card also follows your finger: see "The phone". A card slides to its new place in about a third of a second. Nothing else moves. With Reduce Motion, nothing does.
- Everything works from the keyboard, with a ring around what it acts on, and with a screen reader.

## The window

```
╭──────────────────────────────────╮
│ ● ● ●  All Today Later Any time ▤ ⚙ │
│      ╭────────────────────────╮  │
│      │ 3 any time             │  │   what doesn't fit shares the last card
│     ╭┴────────────────────────┴╮ │
│     │ Rent               1 Feb │ │
│    ╭┴──────────────────────────┴╮│
│    │ Call mum             14:30 ││   due: blue
│   ╭┴────────────────────────────┴╮
│   │ Pay for the internet         │   the front card: 46
│   │ Since yesterday              │
│   │ Tomorrow                Done │
│   ╰──────────────────────────────╯
│     New                       ⌘N │
╰──────────────────────────────────╯
```

- **Order:** what matters most is the front card. The rules are in [SPEC.md](SPEC.md#order). Pressing a card puts it on top, and there it stays, in the menu bar and the widget too, until you finish it, put it off or press another. Nothing marks it: it is in front, and that says enough.
- **A second click within 0.4 seconds counts for nothing,** and neither does a key that is held down. The next card is in the same place by then.
- **Done** finishes the front card, **Tomorrow** puts it off. Done is always on the right, and Tomorrow on the left.
- **A card that isn't due yet has Later instead of Tomorrow,** or Tomorrow would bring a far date closer. It goes to the very end of the stack, and its date stays. So you can leaf through all of them, once around. The next day they are back in their order, except those without a date: they keep their new place among themselves.
- Alone in the stack and not due, a card has only Done, since nothing is behind it.
- **Undo** is there for 5 seconds after either of them, between the two ends of New, so that nothing moves. It puts the item back exactly as it was, and so in front again, unless you have put another one on top since. This matters most for a repeating item, which the archive can't bring back. In the menu bar it is a last command. The archive doesn't show it, since Restore is there. With a screen reader it stays for 30 seconds.
- Pressing the large words opens the item in the quick window.
- Up to six cards stand behind the front one. More share the last card: "3 any time" leads to that filter, "8 more" opens the whole stack, which then scrolls.
- The filters are words in the title bar. Archive and settings replace the stack, and pressing them again, or esc, leads back.
- When something fails, one line above the stack says why.

## Writing

One editor adds and changes items. It is a floating window in the upper middle of the screen, over any app.

- It opens small, with only the text and the days, on "Any time". Type, press ↩, done. "Day & time" adds the calendar, the time and the repeat.
- **The line under the text says what will happen.** If it can't be saved, it says why.
- A repeat starts from the day you picked: every week on that weekday, every month on that date, the last day, or a weekday such as the second Tuesday.
- "Archive" is only there when you change an item.
- It closes when you save, press esc or click elsewhere. A new text is still there the next time, until you save it. **Changes to an item are only made by saving:** closed without that, it is as it was.
- The text has one line, and shows a line break as ⏎. A text too long for the front card scrolls there.

## Menu bar

A small stack as the icon, in the colour of the menu bar, without a number. Clicking it shows **only the front card**, with Done, and the commands: New, Open app, Settings, Quit. There is nothing to type in it.

**Only this Quit ends the app.** ⌘Q in a window and Quit in the Dock close the windows and leave the icon, so that reminders keep coming.

## The phone

`apps/android` follows its page. What the page doesn't say:

- **Swipe the front card: right is Done, left is Tomorrow, or Later.** The buttons say which side is which, and send the card off to that side too, so whoever taps them learns to swipe.
  - The card follows the finger. Both words fade away as soon as it begins to move, in about a quarter of a second, and come back if the card does. The same when a button sends it off.
  - Letting go counts from a third of the width on. So does a quick flick.
  - **Every card can be swiped both ways.** One that is alone and not due comes back from the left.
  - The next card lies behind it as an empty sheet, and that same sheet becomes the front card. With Undo, the card comes back from the side it left to.
  - No tilt and no coloured stamps, as other apps have.
  - Android's Back also starts at the edges of the screen. In the lowest 200 points of the card, the most Android allows, the swipe wins. Above, Back does.
  - Tapping again while a card still flies off does nothing, so that a double tap on Done can't finish two.
- **The keyboard's return key begins a new line.** On the Mac that is ⇧↩, which a phone doesn't have. Save is right above the keyboard.
- **The sheet stands on the keyboard and moves with it.** "Day & time" puts the calendar where the keyboard was, and pressing the text brings the keyboard back.
- **The widget is the front card, and nothing else:** blue if it is due, dark if it can wait, white if there is nothing. No buttons, since a home screen is touched by accident. A long text gets smaller, and you can resize it.
- Login has one button until there is a server, and the settings no "Log in…".
- It stays upright. On its side, a phone has no room to write above the keyboard.
- Text follows the size you set in Android, and rows grow with it. The front card takes smaller type before it cuts a text.
- On a narrow or short phone, fewer cards stand behind the front one, and the calendar scrolls.
- Nothing darkens or ripples under a finger. The words you press get paler for that moment.

## Settings, login, archive

- **Settings:** what it is on the left, the control on the right, in small groups. A change counts at once, so there is no Save.
- **Login:** the icon, the name, and one button for each way in. Google's button has to look the way Google asks for.
- **Archive:** one line per item, the last one first. Each can be brought back or deleted, and deleting asks once. "Keep" is where the bin was, so that pressing twice deletes nothing.

## Keys

| Key | In the window |
|---|---|
| 1 2 3 4 | All, Today, Later, Any time |
| space | done |
| ← | tomorrow, or later. → does nothing, since it once meant this |
| ⌘Z | undo that, for 5 seconds |
| ↩ | open the front card |
| ⌘N ⌘, | new item, settings, in every window |
| esc | back, to all of the stack, or close |

| Key | While you write |
|---|---|
| ↩ | save and close |
| ⇧↩ | line break |
| ⌘1 ⌘2 ⌘3 ⌘4 | any time, today, tomorrow, another day |
| arrows | move through the days, once you are in the calendar. ⇥ goes on to the time |
| ⇥ | from one control to the next |
| esc | close |

## Notifications

The text of the item, and "Done". No app slogan, no "Reminder:", no emoji. The normal system sound, which you can turn off in the system's settings.
