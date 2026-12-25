# Storage

Status: planned, not built.

Plain files only: no database and no cache server. See [decision 0001](../decisions/0001-files-only-storage.md).

## Where files go

There is one base folder, `.bloodyharness`, with the data inside it:

| Mode | Base folder | Data folder |
|---|---|---|
| Development | `<project root>/.bloodyharness` | `<project root>/.bloodyharness/data` |
| Production | `~/.bloodyharness` | `~/.bloodyharness/data` |

The data folder is chosen in this order:

1. `BLOODYHARNESS_DATA_DIR`, if set.
2. In development mode, the project's `.bloodyharness/data`.
3. `data_dir` in `~/.bloodyharness/config.json`, which the Settings screen edits.
4. `~/.bloodyharness/data`.

Development mode is on only when `BLOODYHARNESS_DEV=1`. We don't guess it from finding a `.bloodyharness` folder, because later any opened project could contain one.

The `data_dir` setting lives outside the data folder, since it has to be read before we know where that is. Changing it takes effect when the server restarts and does not move existing files. The Settings screen says so.

## What is stored

```
.bloodyharness/
  config.json            settings, including data_dir
  secrets.json           API keys, readable only by you (0600)
  run/server.sock        how clients reach the server
  data/
    lock                 held by the running server
    providers/<id>.json  one per account: label, settings, custom models, your model changes
    models/<id>.json     synced model lists, safe to delete
    threads/<id>.json    one file per thread
```

Keys sit outside `data/`, so you can put that folder in a backup or synced drive without sharing them. See [decision 0003](../decisions/0003-api-keys-in-a-file.md).

`.bloodyharness/` is in `.gitignore`.

## Rules

- **One server per data folder.** It holds `data/lock` while running, and a second one exits. Only the server reads or writes the data folder.
- **One writer per thread file.** Several replies can be saving at once, each to its own file.
- **Whole-file, atomic writes** with `std.sys.AtomicFile`, so a crash leaves the old or new version and never half of one.
- **Save when it matters:** when the user sends, about once a second during a reply, and when it ends. A reply found unfinished at startup is marked stopped.
- **Every file has a `version` number** for later upgrades.
- **Bad files never crash anything.** See below.
- **IDs are safe file names**, created by the server.
- **Keys never appear** in other files, logs, events or error messages.

## When a file has a mistake

We use JSON for everything. Other formats can also have syntax errors, so what matters is how we handle them:

| Problem | What happens |
|---|---|
| Syntax error in a file | Load the last good copy (`<name>.bak`) and show which file is broken |
| No good copy either | Use defaults, or skip that one provider or thread. Everything else works |
| One bad value, such as text where a number belongs | Use the default for that value and show a warning |
| Unknown field | Ignore it, but keep it when saving |

- **Never overwrite a broken file by ourselves.** The user fixes it or picks **Restore last good copy**.
- The `.bak` copy is updated only after a file has loaded or saved correctly. The copy of `secrets.json` is also `0600`.
- One file per provider and thread limits any damage to that one.
- Tests cover each row, plus empty, cut-off and non-text files.

A prototype confirmed that Blood's JSON decoder reports bad input as an ordinary error, not a crash.

## Thread list

A small `threads/index.json` holds titles, dates and status, so startup doesn't read every conversation. It can always be rebuilt from the thread files, and is if missing or damaged.
