# Files and terminal

Status: in the pipeline, 2026-12-25. Asked for by the user. The parts marked "to try" need an experiment before we plan them in detail.

## Goal

See and change a project's files, and use a real terminal, in the app. Both work on the server's machine, so they work the same on this computer and through SSH.

## Files

- [ ] **A tree** of the project's folder beside the conversation. It can be hidden, and reads each folder only when it is opened. Files that Git ignores are dimmed.
- [ ] **Open** a file with its language's colours, line numbers and find. Images are shown. Very large and binary files say so, and aren't loaded whole.
- [ ] **Edit and save.** If the file changed in the meantime, for example by the model, the app shows the difference and asks. It never overwrites silently.
- [ ] **New, rename, move, copy, delete.** Deleting moves to the Trash where the system has one, and otherwise asks first.
- [ ] **What the model changed** is marked in the tree, with its difference, and can be undone as in the cards.
- [ ] **From file to message:** put a file or some lines into the message box, and open a file from a tool card at the right line.
- [ ] Changes from outside appear by themselves.

## Terminal

- [ ] **A real terminal**, not only commands with output: your own shell, colours, `vim`, `top`, password questions, Ctrl+C, and the right size when the window changes.
- [ ] **Several at once**, as tabs below the conversation, starting in the project's folder.
- [ ] **It goes on when the app closes**, like a reply does. Opening the app again shows it with what it printed before, up to a limit.
- [ ] Select, copy, paste, search, and links that can be clicked.
- [ ] **From terminal to message:** put selected output into the message box.
- [ ] A plain way for one command: type it, see its output live.

To reach another machine you use that machine's server in the app, or type `ssh` in the terminal.

## Decided

- **The server does the work**, the app only shows it. So nothing extra is needed for remote machines, and no new port.
- **What you do yourself asks no permission.** Permission questions are for models. A model can't see or use your terminal and your unsaved files, unless you put something into a message.
- The model's file tools notice that you changed a file, as they do today, and read it again.
- Nothing from a terminal is stored in threads, reports or logs. Its past output is kept only in memory.
- Files that usually hold secrets can be opened by you, but never appear in a message by themselves.

## What Blood has for this

Read in the descriptions of version 0.0.22. None of it has been tried in our app yet.

| Package | What it does |
|---|---|
| `pty` | Runs a program in a real terminal, sets its size, sends signals |
| `vt` | Understands what a program prints and keeps the terminal's screen, with colours, links and wide characters |
| `ui.terminal` | Draws such a screen in our kind of window, with mouse and selection |
| `watch` | Notices changed files |
| `git` | Reads a repository's state and differences |
| `syntax` | Colours for Blood, Rust, Swift, web scripts, Python, shell, JSON, C, SQL and differences |
| `tree_sitter` | Reads code by a language's grammar, for more languages |
| `fuzzy` | Finds a file by a few letters of its name |

## To try first

- **A small terminal** in a test window, with `vim`, `top` and a password question. This decides whether these packages are good enough.
- **Where the screen is kept.** If the server keeps it with `vt`, a new or reconnected app gets the screen at once, and fast output such as `yes` can't flood the connection. It makes the server larger, so measure.
- **Nothing is left behind** when the server is stopped or killed. Commands already have a way for this.
- **Editing long files.** Our message box was built for short text. An editor needs another way to hold and draw 100,000 lines.
- **Linux**, by the user.

A terminal prints text from anywhere, so escape sequences count as hostile: no writing to the clipboard, no opening of links and no answers typed back without you.

## Editing: the design

Accepted on 2026-12-26, before any of it was built, and corrected where building it showed something else. Two rules decide everything else: **a save never replaces something you haven't seen**, and **what you typed is on the disk of this computer a few seconds later**, whatever happens to the server or the connection.

### Who can change a file at the same time

| Who | How it writes | What we can do |
|---|---|---|
| Our model | Through our tools: one lock for each file, and only if the content is what it last read | Everything: the same lock and the same comparison |
| You, in this app or another window | `Save`, new | The same lock and the same comparison |
| A harness, a command, `git`, another editor | Straight to the disk, without asking us | Only notice it: before the save, during it, and afterwards |

What then happens:

- **The model wants to change a file that you saved meanwhile.** It gets "changed since you last read it", as today, and reads it again. This is also true for a change that was still waiting for your answer. No new code, but a test.
- **The model wants to change a file with unsaved text of yours.** It isn't told, since it can't know of unsaved text. It changes the file on disk, and your text stays. The app says so at once, see below.
- **Undoing a model's change** after you saved over it is refused, as today.
- **A harness** may have read the file before you saved, and may write its old idea over yours. We can't stop that. The app shows that the file changed, and your last saved text can be brought back with Undo in the open file.

### When the file on disk changes

- **Nothing unsaved:** the new text appears by itself, at the same place, as today.
- **Something unsaved:** your text stays, and a line above it says "This file changed on disk." with **Compare**, **Take the one on disk** and **Keep mine**. Taking the other one is one step of Undo, so your text isn't lost. Keeping yours allows the next save over exactly that version, not over a later one. Nothing is merged by itself.
- **Gone or renamed:** "This file is gone." Saving then makes it again, but never over something new with that name.

### How a save works

1. The app sends the text in pieces of 256 kB, each after the answer to the one before, with the version that it is based on and a hash of that text. The server collects them in a file in its own folder, not in memory. That file goes when the client does, and the folder is emptied when the server starts.
2. With the last piece the server checks the path again, as for reading, and takes the lock that the model's tools use.
3. It compares. A version is made of the file's number, size and times, so `touch` or `git checkout` can change it without changing the text. If only the version differs, the hash decides.
4. It writes a hidden temporary file beside the old one, gives it the old one's properties (see below), syncs it, and **exchanges** the two names in one step (`RENAME_SWAP` on macOS, `RENAME_EXCHANGE` on Linux). Then it looks at what came out. If that isn't what was expected, somebody wrote in the last moment: it exchanges them back and answers "changed". If even that brings out something new, it stays beside the file under a name that the app tells you.
5. Only then does it answer "saved". The app throws its own copy away on that answer, so the sync here is the full one, down to the drive, not the lighter one of the model's edits.

Where the disk can't exchange names, such as on memory cards, it compares and renames directly. A write between these two steps would be lost. The same is true for a program that keeps the old file open and goes on writing into it. No editor can prevent that. If the server is killed within step 4, the temporary file can stay behind.

Line endings and a missing last line break stay as they were. A file that mixes them shows the `\r` of its Windows lines, so that you see what you change. Files that aren't UTF-8 open for reading only, since saving would damage them. A link inside the project is followed, one that leads out is refused. Changing a file that Git ignores or that holds secrets asks nothing, because you do it yourself.

### What else belongs to a file

Exchanging the names puts a new file in the place of the old one. What the old one had besides its text:

| | What a save does |
|---|---|
| Permissions, extended attributes, ACLs on Linux | Copied to the new file |
| An ACL on a Mac | It can forbid deleting, also our temporary file, so it writes into the existing file |
| Owner and group | Set on the new file, where the system allows it |
| Several names (hard links) | A new file would leave the other names with the old text, so it writes into the existing one |
| A folder that you can't write in | The same: no new file is possible there |
| Any of the first two that can't be kept | The same |
| Date of creation | Becomes that of the save. Not kept |

**Writing into the existing file** happens after the same comparison. It is not one step: a crash or power cut in that moment can leave the file cut or mixed, and another program can read it half written. Your whole text is then still in the app, which only throws it away after "saved", and the next save brings it back.

### Why nothing typed gets lost

- **Unsaved text is kept by the app, not by the server.** Message drafts are kept by the server, but this has to work while the server is gone. One file for each edited file, in the app's own folder, readable only by you: server, project, path, version it is based on, and text.
- It is written one second after the last key, at least every 5 seconds while you type, and before a file, thread, project or window closes. So a crash or a power cut costs at most about 5 seconds. Quitting doesn't ask, since the text is there again next time.
- It is deleted only after the server has answered that exactly this text was saved, and that answer comes after the sync to its disk.
- Unsaved text of a file on a remote server is on **this** computer. Settings shows the folder, how many files and how much, with "Show in Finder" and "Throw away".
- **The connection breaks during a save:** the app can't know whether it worked. When the server is back, the app sends the save once more. The server compares: if the file already has exactly this text, it answers "saved", if it still has the text we started from, it saves, and otherwise it is the case "changed on disk".
- **The server is away:** you go on typing. Save says "Kept here. It is saved once the server is back.", and then does so by the rules above, never without the comparison.
- **The project is removed or the folder is gone:** the text stays in the app's folder, and Settings counts it, shows it in Finder or throws it away. The panel lists what isn't saved in the open project under "Unsaved".
- If the app can't write its own copy, for example on a full disk, it says so above the text.

### The editor itself

The app's own view of a file already draws only the lines in sight, with colours. It got a caret, input methods, and an Undo of its own that notes only what each change replaced, up to 32 MB. Blood's `ui.doc.Document` was tried first. Measured with it, in a release build on a busy computer:

| Text | One key | Finding all lines again |
|---|---|---|
| 5,000 lines, 0.2 MB | 0.01 ms | 0.1 ms |
| 100,000 lines, 4 MB | 0.2 ms, slowest 0.8 ms | 1.8 ms |
| 100,000 lines, 10 MB | about 1 ms, slowest 29 ms | 2.7 ms |
| 1,000,000 lines, 60 MB | 6 ms, slowest 80 ms | 20 ms |

So files up to **4 MB** can be edited, as a setting. Larger ones say so, with "Open in editor" beside them. Not measured yet: colours after each key, long lines, input methods, and memory.

### Also decided

- **Secret files.** Their unsaved text stays only in memory. A line above it says so, and closing the file or the app asks first. A setting allows keeping it on this computer like any other; it is off.
- **Several windows on one file** share no typing. The second one to save gets "changed on disk".
- **A question about a model's change** to a file with unsaved text of yours says: "You have unsaved changes in this file." Only you see that, the model doesn't.
- **Deleting on a remote server** can't be undone: there is no Trash that you could reach. So it always asks and says that nothing brings it back, with the number of files if it is a folder.

### Order

1. `Save` in the server with the exchange, and its tests, with a program that writes at every step of it.
2. Typing, Undo and unsaved text in the app.
3. Changed on disk, and comparing.
4. New, rename, move, copy and delete. They never replace anything: a name that is taken is refused. Delete goes to the Trash on this computer, and asks first where there is none.

Each step can be released by itself.

## Later

- **Pictures** larger than 32 million points aren't shown, and a PNG already above about 28 million, so that decoding never takes more than about 150 MB. Showing them would need decoding in strips.

## Order

1. Seeing files, then changing them. It needs little that is new.
2. The small terminal as an experiment, then the real one.
3. A better editor, as far as you miss it. For large changes, "Open in editor" stays the way.

It comes after the [small features](small-features.md) and the screens for [remote servers](phase-2.md). Seeing files can be built at the same time as [other harnesses](harnesses.md), since it touches other code. The [sandbox](later.md#a-sandbox-for-commands) doesn't apply to your own terminal.
