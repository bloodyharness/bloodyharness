# Storage

Status: built in `packages/store`, tested on macOS only. Still to do: a button for **Restore last good copy**. The command is there.

Plain files only: no database and no cache server. See [decision 0001](../decisions/0001-files-only-storage.md).

## Where files go

There is one base folder, `.bloodyharness`, with the data inside it:

| Mode | Base folder | Data folder |
|---|---|---|
| Development | `<project root>/.bloodyharness` | `<project root>/.bloodyharness/data` |
| Production | `~/.bloodyharness` | `~/.bloodyharness/data` |

The data folder is chosen in this order:

1. `BLOODYHARNESS_DATA_DIR`, if set.
2. In development mode, the `.bloodyharness/data` of the checkout or project.
3. `data_dir` in `~/.bloodyharness/config.json`, which the Settings screen edits.
4. `~/.bloodyharness/data`.

`BLOODYHARNESS_HOME` names another folder that `.bloodyharness` lies in, instead of the home folder. The app sets it for a server in a container, to have its data in a volume. It has to be a whole path, and `BLOODYHARNESS_DEV=1` goes before it.

Development mode is on in two cases:

- **The program lies in `build/` of a checkout,** at any depth, which is a folder with `workspace.blood`. The checkout is the project then, whatever the current folder is. So a build never uses the data, lock or socket of the installed app, and each worktree has its own.
- **`BLOODYHARNESS_DEV=1`.** The current folder is the project then.

Any other value of `BLOODYHARNESS_DEV`, such as `0`, turns it off, also in a checkout. `BLOODYHARNESS_HOME` does so only for a program that is in one. We don't guess it from finding a `.bloodyharness` folder, because any opened project could contain one.

The `data_dir` setting lives outside the data folder, since it has to be read before we know where that is. Changing it takes effect when the server restarts and does not move existing files. The Settings screen says so.

### When the data folder isn't there

A chosen folder may lie on a disk that isn't connected. Beginning anew in its place would look as if all threads were lost, so:

- **A chosen folder is made when it is chosen,** by saving the settings or with the app's page below, and only if the folder it lies in is there. A start never makes it. Only the usual folder is made at the first start, also the one in a container.
- Every data folder has an ID in its `folder.json`. `data-folders.json` in the base folder remembers which paths were in use. So a folder that is there but empty, such as the place where a disk is usually mounted, is told apart from a new one.
- If the folder is missing, or is empty though it was in use, the server runs **without data**. It makes nothing there, says so to every client, and looks every 5 seconds. Once the folder is back it goes on by itself. See [a server without its data](client-server.md#a-server-without-its-data).
- The same happens when the disk goes away while the server runs, after two looks in a row. Until then writing fails: folders inside the data folder are never made together with the data folder itself, and files directly in it are written only while its `folder.json` is there.
- If `BLOODYHARNESS_HOME` names a folder that isn't there, the server doesn't start.

## What is stored

```
.bloodyharness/
  config.json            settings, including data_dir
  data-folders.json      the data folders that were in use, with their IDs
  secrets.json           API keys, readable only by you (0600)
  server.lock            held by the running server
  run/server.sock        how clients reach the server
  data/
    lock                 held by the running server
    folder.json          the ID of this data folder
    providers/<id>.json  one per account: label, settings, custom models, your model changes
    models/<id>.json     synced model lists, safe to delete
    threads/<id>.json    one file per thread
    projects/<id>.json   one per project: name, folder, permissions
    prompts/<id>.json    one per saved prompt
    calls/<thread>/<call>.json  what a tool call did: question, diff, full output, and the file before an edit
    running/, waiting/   empty files that name the calls whose command runs, or that wait for your answer
    files/<thread>/<id>.txt  the files you put in messages
    files/new/           those that aren't in a message or a thread's draft yet
    usage/<year>-<month>.jsonl  one line per request to a provider: tokens, cost, time. No text
    usage/under-way/<id>.json   a note of a request that hasn't ended. The next server makes the record of one that a killed server left, marked `cut_off`
    prices.json          the synced price list, safe to delete
    drafts.json          what you typed under New thread, by project
    terminals.json       which terminals there were and how they ended, nothing of what was in them
```

Keys sit outside `data/`, so you can put that folder in a backup or synced drive without sharing them. See [decision 0003](../decisions/0003-api-keys-in-a-file.md).

`.bloodyharness/` is in `.gitignore`.

## Rules

- **One server per base folder and per data folder.** It holds `server.lock` and `data/lock` while running, and a second one exits. The system releases both if the server is killed. Only the server writes these files.
- **One writer per thread file.** Several replies can be saving at once, each to its own file.
- **Whole-file, atomic writes** with `std.sys.AtomicFile`, so a crash leaves the old or new version and never half of one.
- **Save when it matters:** when the user sends, about once a second during a reply, and when it ends. A reply found unfinished at startup is marked stopped.
- **Every file has a `version` number** for later upgrades, separate from the protocol's. It is 2 now. See [old files](#old-files).
- **Bad files never crash anything.** See below.
- **IDs are safe file names**, created by the server: 1–64 of `a-z`, `0-9`, `-` and `_`. No upper case, because a Mac treats `A` and `a` as the same file.
- **Private:** files are `0600`, and folders we create are `0700`. A data folder you already had keeps its permissions.
- **Keys never appear** in other files, logs, events or error messages.

## When a file has a mistake

We use JSON for everything. Other formats can also have syntax errors, so what matters is how we handle them:

| Problem | What happens |
|---|---|
| Syntax error in a file | Load the last good copy (`<name>.bak`) and show which file is broken |
| No good copy either | Use defaults, or skip that one provider or thread. Everything else works |
| One bad value, such as text where a number belongs | Use the default for that value and show a warning |
| Unknown field | Ignore it, but keep it when saving |

- **Restoring** (`RestoreFile`) puts the last good copy in the damaged file's place and keeps the damaged one as `<name>.broken-<n>`. Only a file that the store has listed as a problem, and that has a good copy, can be named. Any other path is refused.
- **Never lose a broken file.** Loading never changes it. If the user saves over it, it is first copied to `<name>.broken-<n>`, which is listed as a problem until deleted.
- **Deleting a key** removes it from `secrets.json` and its `.bak`. If `secrets.json` is damaged with no good copy, deleting fails and says so, because the key may still be in there. Any `secrets.json.broken-*` copy is reported, since it may still hold keys.
- **An account whose type, hosting, sign-in or address can't be read is loaded disabled.** Guessing could send a key to the wrong company.
- **A missing file is not a broken one:** its `.bak` is ignored, because the user may have deleted it.
- **A value that makes no sense**, such as an idle time of 0, is replaced by its default and reported.
- **If only the `.bak` can't be written**, the save still counts, and the problem is listed until it is fixed.
- The `.bak` copy is updated only after a file has loaded or saved correctly. The copy of `secrets.json` is also `0600`.
- One file per provider and thread limits any damage to that one.
- Tests cover each row, plus empty, cut-off and non-text files.

A prototype confirmed that Blood's JSON decoder reports bad input as an ordinary error, not a crash.

### Permissions that can't be read

A mistake in a file must never allow more than you wrote. So these don't fall back to the usual default:

| Can't be read | Counts as |
|---|---|
| One rule | Ask. For files outside the project: never |
| The mode, or all permissions | Every rule asks. A rule that can be read as "never" stays |
| An allowed command | Not allowed |
| An entry in a list of secret names | Everything is secret |
| A thread's project | No project, so no tools |
| The whole file, using the last good copy | Every rule asks, and no command is allowed. Restoring the good copy brings the old permissions back |

A misspelled field name counts as an unknown field and isn't reported.

### Tool calls

- **A call and its result stay together**, because providers refuse one without the other. A lost result is replaced by one that says so. A lost call takes its result with it.
- **Records in `calls/` have no `.bak`.** The conversation doesn't need them, and they can be 20 MB. A damaged one costs only its details and undo.
- **Deleting a thread** removes its file first, then its records. If that is interrupted, the next start finishes it. Records stay as long as the thread's file exists, even unreadable, and also when there are no thread files at all, since the folder was more likely moved.

## Files of a newer version

Someone can open the folder with an older version, such as the last release after a test of the next one. Lists such as the kinds of errors, parts and permissions may have grown in between. A name that begins with a capital letter and that this version doesn't have counts as **newer**, not as damage:

- **It is read as the nearest thing we know**, from the table in `packages/protocol/newer.blood`. A kind of part becomes `PartBody.Other` with its JSON, and the app says that something there needs a newer version. Permissions, accounts and harnesses follow the rules above: every rule asks, and the account or harness is off.
- **Saving leaves the name in the file.** `save` compares three things: the file, what we would have written without a change, and what we write now. Where the last two are the same, the file keeps what it has. Only what was really changed is written. A message is found by its ID, so choosing another version of a message is fine, too.
- **It is no problem to tell the user about**, except in `config.json` and the other files that people write themselves: there it may be a slip.
- **A file with a higher `version`** is read as well as we can and never written. The save fails with words that say so.
- **Files of its messages aren't cleaned up**, since what we can't read might name them.
- **Who adds a name to one of these lists** adds it to the table's test as well. The test reads the sources, and fails for a list that isn't in the table.

Versions before 2026-12-26 don't do this. They count a new name as damage: they keep the old file as `.broken-1` and write their default.

## Old files

Version 1 kept a message's words in `text`, and an error as a plain text. Both still open: the words become one text part, and the error one of the kind "provider". The next save writes `parts` and drops `text`, while all other unknown fields stay. An old file isn't changed until something in it is saved.

In a damaged list of parts, each good part is kept, and the file is reported. A part whose data for its adapter (`extra`) is damaged keeps its text.

## Thread list

A small `threads/index.json` holds titles, dates and status, so startup doesn't read every conversation. It can always be rebuilt from the thread files, and is if missing or damaged. Each entry records the file's size, date and inode, so edits made by hand are noticed.

**Reading never holds anything up.** The server compares the files with what it knows, and reads only those that are new, changed or damaged: four at a time, the last changed first, and without a lock that others need. A list waits for them for at most 0.1 s. Then it says that more are being read. Each follows as `ThreadChanged` once it is read, and `ThreadsRead` at the end. Until then the app shows "Reading your threads…". An app from before that shows the threads as they come.

A good copy that is missing is written later in the background, and with long rests. The list remembers which are still due.

Measured on a Mac with 1,000 threads of about 55 KB: 8 ms to open and list. With a missing list, all are read after about 0.14 s on a busy Mac, a Stop meanwhile takes 4 ms, and the good copies are there after 12 s. A thread with 200 tool calls of 32 KB opens in 25–42 ms and saves in 62–110 ms, so rewriting the whole file is fast enough. A tool record of 22 MB saves in about 0.1 s.

An entry also says whether the thread is pinned or archived, and whether another harness writes it. When its version is raised, the first start after an update rebuilds the list once.

**Drafts** are written about 2 seconds after the last change, and when the server stops. A crash can lose those 2 seconds. A thread's draft is in its own file.

## Files in messages

A thread names its files in `attachments` of a message, a queued message or its draft, and their content is in its folder below `data/files/`. A file never changes once it is there, and has no `.bak`. If it is gone, the model gets a line that says so. The rules for deleting are in [the design](../phases/attachments.md#text-files-as-built).

## Saved prompts

`data/prompts/<id>.json` has a name, a text and, for a prompt of one project, its `project_id`. Each has a file of its own, so one that is damaged costs only itself. A prompt without a readable text or project is left out, because a prompt of one project must not turn up in all the others.

There can be 500, each up to 64 KB, and together 8 MB, so that the list fits in one message. The server does nothing with `{{places}}`: only the app does.

## Other harnesses

A harness is set up like an account, and its ID can stand wherever an account's can. The entry says which program runs with your rights, so only you can create or change it. An entry that is damaged, or restored from its backup, is turned off.

- `data/harnesses/`: the entries.
- `data/harness-info/`: what each last said about itself.
- `data/harness-programs/`: the programs that run now, so that they can be ended after a crash.
- The values of hidden variables are kept with the keys in `secrets.json`.

A type that is stored as a file must not have a field called `version`: every file already starts with one.
