<p align="center"><img src="docs/images/icon.png" width="128" alt=""></p>

<h1 align="center">chill</h1>

<p align="center"><b>Shows you the one thing that matters now.</b><br>
Everything else waits behind it, until its time comes.</p>

<p><picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/hero-dark.png">
  <img src="docs/images/hero-light.png" alt="chill on a Mac and on an Android phone. One large blue card is in front, “Call Anna back” at 14:30, and the other items stand behind it, each with its name and day.">
</picture></p>

chill is for tasks, reminders and small notes you don't want to forget. Write one down, say when it matters if it does, and stop thinking about it.

There are no folders, tags, priorities or badges, and nothing asks for your attention. You see a stack of cards. Finish the front one, and the next takes its place.

**It knows what goes on top.** First what is about to happen, then what is due, then what can wait. If you see it differently, press any card, and it stays in front until you are done with it.

## On your Mac

<p><picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/mac-dark.png">
  <img src="docs/images/mac-light.png" alt="The menu bar icon with its panel, which shows only “Call Anna back”, and the quick window, in which “Dinner with Marta” is set for Friday at 19:00.">
</picture></p>

- **One click in the menu bar** shows the one thing to do now.
- **A quick window** opens over whatever you are doing. Type, press return, carry on. Give `chill://add` a hotkey, in Raycast for example.
- **A command line,** so that scripts and AI agents can add and finish things too.

## On your phone

<p><picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/phone-dark.png">
  <img src="docs/images/phone-light.png" alt="The widget with “Pick up the parcel”, the sheet for writing with its calendar, and a reminder with a Done button.">
</picture></p>

- **A widget** keeps the front card on your home screen.
- **Swipe right** when it is done, **left** for tomorrow.
- **Reminders** come back once a day until you are done, and Done is right on them.

## Get it

**Android 9 or later:** add `https://github.com/diachkow/chill` to [Obtainium](https://github.com/ImranR98/Obtainium), which also keeps it up to date. Or download the [latest version](https://github.com/diachkow/chill/releases/latest) yourself.

**macOS 15 or later, on Apple silicon:** paste this into Terminal. To update, quit chill in the menu bar and do the same again.

```sh
cd /tmp && curl -fLO https://github.com/diachkow/chill/releases/latest/download/chill-mac.tar.gz &&
  rm -rf /Applications/chill.app && tar -xzf chill-mac.tar.gz -C /Applications && open /Applications/chill.app
```

You can also [download it](https://github.com/diachkow/chill/releases/latest/download/chill-mac.tar.gz) in a browser, and move chill to your Applications folder. Then macOS refuses to open it the first time, because chill isn't registered with Apple: allow it in System Settings → Privacy & Security → Open Anyway.

The command line is inside the app. This makes it available:

```sh
sudo mkdir -p /usr/local/bin && sudo ln -sf /Applications/chill.app/Contents/MacOS/chill /usr/local/bin/chill
```

You need no account, and your items stay on your device. For now, each device has a list of its own. Sharing one between them is [what comes next](docs/ROADMAP.md).

## More

[What it does in detail](docs/SPEC.md) · [Why it looks like this](docs/DESIGN.md) · [How to work on it](docs/DEVELOPMENT.md)

Written in [Blood](https://github.com/anomalyco/blood).
