---
name: gitmoji-commit
description: Commit work in the chill repo with gitmoji messages and small, complete increments. Use for every commit here, whether the user asks for one or you reach a finished increment yourself.
---

# Commit

## Is it ready?

One commit is one finished increment. If someone installed the app from it, everything visible would work.

- It does one thing. If the message needs "and", split it.
- It includes its tests, its document changes and its `package.lock` changes.
- `mise run check` passes. Skip it only if no Blood, C, Java or script file changed.
- If the phone or desktop app could look or behave differently, you have looked at it.

If a feature is too big, slice it so that each part is useful alone: showing notes first, then changing them. Don't slice by layer, which leaves code nothing uses.

## Message

```
<emoji> [(scope):] <message>

[why, if the message doesn't say it]
```

- Use the emoji itself, not the `:shortcode:`.
- Imperative, capitalised, no final full stop, about 50 characters and 72 at most.
- Scope is optional: `core`, `cli`, `android`, `desktop`, `drive`, or another package.
- Choose by intention, not by file type. A bug fixed in a stylesheet is 🐛.

```
✨ (cli): Add a command to finish a task
🐛 (core): Keep a reminder on the last day of a short month
💄 (android): Give long notes room to breathe
```

| | Use for | | Use for |
|---|---|---|---|
| 🎉 | Begin a project | ⚡️ | Improve performance |
| ✨ | New feature | 🔥 | Remove code or files |
| 🐛 | Bug fix | ⚰️ | Remove dead code |
| 🚑️ | Critical hotfix | 🚚 | Move or rename |
| 🩹 | Small non-critical fix | ➕ ➖ | Add or remove a dependency |
| 💄 | UI and styling | ⬆️ ⬇️ | Upgrade or downgrade dependencies |
| 🚸 | Usability | 📌 | Pin a dependency |
| ♿️ | Accessibility | 🔧 | Configuration files |
| 💫 | Animation | 🔨 | Development scripts |
| 👔 | Business logic | 📦️ | Packaging |
| 🗃️ | Database changes | 🍱 | Icons and assets |
| 🦺 | Validation | 📝 | Documentation |
| 🥅 | Error handling | 💬 | User-facing text |
| ✅ | Tests | 🙈 | `.gitignore` |
| ♻️ | Refactor, same behaviour | 🔖 | Release or version tag |
| 🏗️ | Architecture | 💥 | Breaking change |
| 🎨 | Code structure or format | 🔒️ | Security or privacy |
| 🚨 | Compiler or linter warnings | ⏪️ | Revert |

The full list is at https://gitmoji.dev. Don't use 🚧 (work in progress) or 🧪 (failing test): `main` always works.

## Commit

```sh
git status --short
git add <the files of this increment>    # never `git add -A`
git diff --cached
git commit -m "✨ (cli): Add a command to finish a task"
git push    # once there is a remote
```

- Work directly on `main`. Push after every commit, once there is a remote.
- Commits are signed. If signing fails, tell the user. Don't turn it off.
- If a push is rejected, `git pull --rebase`, rerun the check and push. Never force-push.
- Never use `gh`: it is signed in to the user's work account.
