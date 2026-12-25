# chill

A minimal, distraction-free app for tasks, reminders and pieces of text you don't want to forget. For Android and macOS, written in [Blood](https://github.com/anomalyco/blood).

There is no app yet, only the tools to build one. [The spec](docs/SPEC.md) says what it will be, and [the roadmap](docs/ROADMAP.md) what comes next.

## Develop

You need a Mac with Apple silicon, Xcode, and [mise](https://mise.jdx.dev), which installs the rest:

```sh
mise trust
mise install      # Blood, Java and Android's installer
mise run setup    # the Android SDK and an emulated phone, 6.5 GB. Asks you to accept Google's licences
```

The SDK goes into mise's own folder, and the phone into `.android` here, where it grows to a few more GB. Nothing else on your Mac changes. `mise tasks` lists what you can run.

Neither the phone nor the macOS app ever shows up on your screen while it is tested. Look at them through screenshots: `mise run phone shot home` and `mise run desktop shot home`. The second needs the Screen Recording permission for your terminal.

[AGENTS.md](AGENTS.md) has the architecture and the rules for working on the code.
