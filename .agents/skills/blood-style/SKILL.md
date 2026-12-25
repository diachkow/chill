---
name: blood-style
description: Rules and coding standards for the Blood in the chill workspace, covering types, errors, effects, ownership, modules, C and Java code, formatting and end-to-end tests, plus the compiler traps already hit. Use whenever writing, changing or reviewing any .blood, package.blood, .c, .m or .java file in this repo, including small fixes.
---

# Blood in chill

Blood is new and changes quickly, so trust the compiler and `blood guide`, not your memory. Read `blood guide language`, `effects` and `ownership` before your first change, and `ffi` before touching C. `blood map --sig 'std.*word*'` finds what already exists. Our rules win where they differ, above all on [tests](#tests).

Let the language carry the design: a signature with `needs` and `fails` instead of an object holding its dependencies, an enum instead of flags, a `linear` type instead of a comment that says "close this".

## Types

- **Make wrong states impossible to write.** A type of its own instead of a bare `u64` or `str`, an enum instead of two bools. No sentinels such as `""` or `-1`: use `Option`.
- **Parse at the edge, then trust the type.** Text becomes a time once. A range belongs in the type, whose `check` gives an `Option`:

```blood
/// A time of day, in minutes since midnight.
pub type Minute = u16 where self < 1440

priv fn minute(count: u16) -> Option<Minute> { Minute.check(count) }
```

- Name every variant in a `match`, without `_ =>` on our own enums, so a new variant shows every place to update.
- `@derive(Copy)` on small values. Derive `Eq` where something compares, and `Show` only on what may be printed. `"$x"` needs `Show`, so a type without it, such as one for a secret, can't slip into a message.
- `priv` on a field stops others from building the value, not from reading it.

## Errors

- One error type per area, named in `fails`. Every one has `message(e) -> str`, which is what the user reads: lowercase, no final full stop.
- **An error is a struct.** If there are several kinds, they are an enum in its field `kind`, as in `std.sys.IoError`. The reason is `catch`: among several error types it can take a struct apart, but has to list an enum's variants one by one.

```blood
@derive(Copy, Eq)
pub struct ParseError { pub kind: ParseError.Kind }

@derive(Copy, Eq)
pub enum ParseError.Kind { Empty, TooLong }

@derive(Eq)
pub struct StorageError { pub reason: str }

priv fn record(input: str) -> u64 fails { ParseError, StorageError } {
    if input.is_empty() { fail ParseError { kind: .Empty } }
    if input == "?" { fail StorageError { reason: "disk full" } }
    input.len()
}

priv fn explain(input: str) -> str {
    try { "${record(input)?}" } catch {
        ParseError { kind } => if kind is .Empty { "write something first" } else { "too long" }
        StorageError { reason } => "could not save: $reason"
    }
}
```

- A plain enum is fine for an error that never shares a `fails` with another. A single error can be bound whole: `f() catch { problem => .. }`.
- Pass on what you don't handle with `_ => ?`. Never swallow a failure with `_ => value` or `??` unless a comment says why it can't matter.
- Don't let a trap stand in for an error: `v[i]`, `Minute(x)` and plain arithmetic are for what can't go wrong. Input, files, the network and the database can. `+`, `-` and `*` stop the program when they overflow: where input could do that, use `checked_add` and its siblings, which fail with `std.Overflow`.

## Effects

- A function that touches the outside world `needs` a service, and says exactly which. `needs { std.sys.Fs }`, never `std.sys.Host`.
- **Only `main` provides.** The compiler insists for `std.sys.Host` and for every layer with C behind it. A test's `provide { std.sys.Host }` is for running programs.
- Add a service only where the outside world begins, in the core's words: `save a note`, not `run a query`. Don't wrap a service in functions that only pass the call on.
- A service that is called from another thread is a `shareable service`, and so is every `extern service` its layers use.
- State belongs in the layer that needs it. A layer around another of the same service adds to it, without the caller knowing.
- Something that must be closed is a `linear struct`, paired with `defer` in the next line:

```blood
priv linear struct Statement { raw: u64 }

priv fn prepare(raw: u64) -> Statement { Statement { raw } }

priv fn finish(move s: Statement) {
    let Statement { raw } = move s
    let _ = raw
}

priv fn read() -> u64 {
    let s = prepare(7)
    defer finish(move s)
    s.raw
}
```

## Ownership

- Borrow in parameters. Take `move` only to keep the value. Return owned values, or a `view` of an argument when copying would be a waste.
- `.clone()` is the only copy, and each one should have a reason.
- `for x in xs` borrows, `v.get_view(i)` borrows, `v.get(i)` clones. `v[i]` traps past the end.

## Files and names

- A file per topic (`note.blood`, `reminder.blood`), all with the package's namespace. Not per kind of code: no `types`, `utils`, `helpers`.
- Name the namespace once: `chill.settings.Error`, not `SettingsError`. A type that belongs to one other is `Owner.Companion`, as in `ParseError.Kind`.
- `parse` reads text, `to_*` copies, `into_*` consumes, `from_*` builds. `message` is for the user.
- `pub` for what another package uses, `priv` for everything else. Never leave an item bare: that is public today and private in a later version.
- `///` on what the name and types don't say: errors, invariants, units. Comments explain why.

## Formatting

There is no formatter, so keep to this by hand, and run `mise run check`:

- 4 spaces, lines up to about 140 characters, one blank line between definitions, one statement per line, no `;` except in a service's operations.
- A body that is one expression may stay on the line of its signature if it fits.
- If a signature doesn't fit, `needs` and `fails` each get a line of their own, indented once.
- Short lists and enums on one line with commas. Longer ones have an item per line without commas. A trailing `,` never.
- Names in `needs` and `fails`: ours first, then `std`, each in alphabetical order.
- Leave out what the compiler knows: types of locals, `return` at the end, number suffixes.
- Text over several lines goes in `"""`, whose content starts on the next line. The closing `"""` sets the indentation that is removed.

## C, Objective-C and Java

- One `ffi` file per package declares the `extern service`, and nothing else calls it. Its functions are `priv`.
- Use a C file only when Blood can't call the API directly. It does one thing, returns a status, copies into a buffer the caller owns, and frees what it allocates. Build it with `-Wall -Wextra -Werror`.
- `[u8]` becomes a pointer and a `size_t`, `mut n: u64` a `uint64_t *`. `str` can't cross.
- **A C string that can be NULL is `Option<std.ffi.CStr>`,** as a parameter and as a result. A NULL in a plain `CStr` kills the program when it is read.
- `CStr.from_str` lives only inside its `provide { std.mem.Arena }`.
- Java is for what only Android's Java can do. It passes on to Blood and decides nothing: see the `build-android` skill.

```blood
pub extern service Environment {
    priv fn getenv(name: std.ffi.CStr) -> Option<std.ffi.CStr> = "getenv";
}

priv fn shell() -> str needs { Environment } fails { std.Malformed } {
    let .Some(value) = Environment.getenv(c"SHELL") else { return "none" }
    value.to_str()?
}
```

## Dependencies

- First the standard library, then what macOS or Android has, then one of Blood's own packages with `source: .Blood`, which takes the tag of our version. Nothing else without asking.
- An external package gets `caps: []`, or only what it can't do without.
- Commit `package.lock`.

## Tests

As few as possible, only against severe harm, and only under `tests/`: read "Testing" in AGENTS.md before adding one. No `test` block next to the code, whatever `blood guide testing` says.

- Prefer `ensures`, or one `verify.property` in `tests/rules`, to several examples of the same rule.
- Every test that runs a program gets a new folder and closes it with `defer`. `../kasa-blood/tests/apps` shows how to run a program in one.
- Name the test after the behaviour: `test "a finished task leaves the list and can be brought back"`.
- Check what a user could see: output, exit code, the next command's answer. Don't open the database to check a result. Preparing a broken or newer file is fine.
- Never wait with a sleep, nor for a reminder to be due: give the program a clock.
- Don't add hidden commands for tests.
- `assert` shows what it compared, so one fact per `assert`.

## Traps

Most were found in Kasa, on Blood 0.0.20. If one is gone in our version, remove it.

| You see | Because | Do |
|---|---|---|
| `view_escapes` on `f(s[1..])` | a `str` result might still point into the slice you passed | `f(s[1..].clone())` if you keep the result |
| `no method .to_owned on str` | a slice of a `str` counts as a `str` | `.clone()` |
| `use_after_move` after `[entry.key]` | a list literal takes its items | `[entry.key.clone()]` |
| `catch` wants cases of an error you didn't expect | it covers the arguments of the call too | put the argument in a `let` first |
| `fork body may raise at most one error type` | a task has one error type | wrap them in one |
| `linear_not_consumed` around `errdefer close(move x)` | `x` moves again later in the same block | put the `errdefer` in an inner block |
| the callback of `Vec.drain_with` can't use `?` | it can't fail | for processes use `std.sys.run_batch` |
| `match try f() {` doesn't parse | | `let answer = try f()`, then `match answer` |
| `expected std.text.Char` for `' '` | it is a type with a rule | `std.text.Char(' ')` |
| `unsupported construct: field_default` | a tuple can't be a default | use a small struct |
| no `impl` of a trait for a type, both from elsewhere | one of them must be ours | wrap the type in a struct |
| `no method .x on T` for a method you can see | a `priv` method is private to its file, a `priv` function is not | make it a function, or `pub` |
| `its type has no Eq impl` on `Option<Minute>` | a type with a rule gets no `Eq` of its own | write the `impl std.Eq` |
| `its state is not Shareable` | an open database in the layer of a `shareable service` | open it in every call, as `pkg/sqlite` |
| `trim()` leaves a no-break space | it knows only ASCII | replace `\u{a0}` and `\u{202f}` first |
| `use_after_free` when reading a buffer C filled | a `CStr` can't point into an arena | `std.text.from_utf8_lossy(out[0..len])` |
| `/* */` is refused | only `//` and `///` exist | |
| a key bound in a window does nothing | pkg/ui drops keys beyond twice the window's `capacity` | raise `capacity` |
| the last line of text in a window is cut off below | pkg/ui counts wrapped lines too low | give it the height yourself, as `message` in `../kasa-blood/apps/desktop/controls.blood` |
| a built program is killed at once | `strip` broke its signature | don't strip |
| `requires capability .Env, not granted` | our own package lists `caps` in its manifest | leave `caps` out of our packages, `needs` says it |
