# Files and terminal

Status: in the pipeline, 2026-12-25. Asked for by the user. The terminal is built, in the [server](#the-server-part) and in the [app](#the-app-part), and needs [tests by hand](../testing-by-hand.md). Its search, its links and "put into the message" come later. Editing long files still needs an experiment.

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

- [x] **A real terminal**, not only commands with output: your own shell, colours, `vim`, `top`, password questions, Ctrl+C, and the right size when the window changes.
- [x] **Several at once**, as tabs below the conversation, starting in the project's folder.
- [x] **It goes on when the app closes**, like a reply does. Opening the app again shows it with what it printed before, up to a limit.
- [x] Select, copy and paste.
- [ ] Search in what was printed, and links that can be clicked.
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

Read in the descriptions of version 0.0.22. The server uses `pty` and `vt`. `ui.terminal` was tried in the experiment.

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

- **Editing long files.** Our message box was built for short text. An editor needs another way to hold and draw 100,000 lines.
- **Linux**, by the user. The terminal was tried on a Mac only.

## Result of the terminal experiment

A small stand-in server ran a program with `pty`, kept its screen with `vt` and sent changes. A test client stood in for the app. The code is gone from the project: its screen and tests moved to `packages/terminals`, and the rest is in Git at 56bf433. Measured on 2026-12-25 on an Apple Silicon Mac that was busy with other work (load 20 to 26 on 8 cores), so expect better numbers on a quiet one.

**The packages are good enough, and the server should keep the screen.**

| Question | Answer |
|---|---|
| Real programs | `zsh`, `vim` and `top` are drawn correctly, checked in pictures made without a window. So are Nepali, Japanese, a flag and emoji. Ctrl+C, a changed size and noticing `read -s` work |
| Same screen on both sides | 150 random runs of 60 steps, and the recorded programs cut into pieces of 1 to 100,000 bytes, gave the same text, colours and cursor |
| Size of the server | 5.34 MB to 6.34 MB, so 1.0 MB more. The limit is 10 MB. Mac with Apple Silicon only |
| Memory, idle terminal | about 0.06 MB |
| Memory, 10,000 lines of 140 columns | about 11 MB, or 3.4 MB after `vt` compresses old lines |
| Key to changed screen at the client | here: median 0.14 to 0.24 ms, 95% under 4 ms. Through SSH to this computer: median 0.35 ms, slowest 178 ms. A real network adds its own delay |
| Drawing one screen | 4 to 8 ms, in a build that wasn't optimised |
| `yes` for 5 seconds | about 270 screens and 10 to 11 MB sent, a quarter of one core for the server. Ctrl+C gave the prompt back after 3 to 38 ms |
| Other replies during `yes` | a word due every 20 ms still came every 20 ms. 95% came within 39 ms (25 ms without `yes`), the slowest after 144 ms (54 ms without) |
| Printing a file of 100 MB | 4.7 s, with 5.4 MB sent |

The limit of 60 screens a second matters. Without it, `yes` sent 56 MB in 5 seconds.

### What is left running

Five programs were started in an interactive shell: one in front, one in the background, one with `nohup`, one that ignores signals, and one that made a session of its own.

| The server | Left with `pty` alone | Left with a watcher |
|---|---|---|
| stops normally | own session | own session |
| is ended, killed or crashes | `nohup`, ignores signals, own session | own session |

- **The way commands use can't close this gap.** It ends leftovers at the next start, and needs the shell to be still there. A terminal's shell ends at once when the server dies, so what remains can't be told from strangers.
- **A watcher can.** It is a second process of the same program, waiting on a pipe from the server. When the pipe closes, for whatever reason, it ends every process in the terminals' sessions. It took 0.07 s. If the watcher itself is killed, the gap is back.
- **A program that makes its own session** gets away in every case, as it does from other terminals. People do this on purpose, for example with `tmux`.

### Hostile output

24 tricks and several endless sequences of up to 200 MB were tried against `vt`.

- **Nothing but text, colours, the cursor and a few chosen modes reaches the app**, because the server writes the changes itself. Clipboard, links, pictures, notifications and `tmux` commands stay out.
- **`ui.terminal` alone isn't safe enough.** Given the same output directly, it asks us to write the clipboard and answers questions with text such as the terminal's name. The app must therefore also refuse these, in case a server is hostile.
- **Answers:** only the cursor's place, the kind of terminal and the state of a mode are answered. They hold digits and signs only. Programs like `vim` need them. `vt` never gave the title back.
- **Titles** can hold characters that turn the direction of writing. We must remove them.
- **Endless sequences** never stopped it. Memory stayed under 15 MB, except 50 MB when every letter had its own colour. That case also made one message of 1.6 MB.
- **Pictures** are kept by `vt` up to 64 MB for each terminal, though we never show them. A limit of 0 turns that off, and was tried.

## Plan for the terminal

### Who owns what

| Part | Owns |
|---|---|
| Server | The program, its screen, its past output, the limits, and which terminals exist |
| Watcher | Ending what is left when the server is gone |
| App | A copy of the screen for drawing, selecting and searching, and the tabs |

### Protocol

All of it belongs to one feature, `terminal`, so an older server simply doesn't offer it. `packages/protocol/terminals.blood` has the types.

| Command | Meaning |
|---|---|
| `OpenTerminal` | A shell in a project's folder. The answer has its ID and its number in that project |
| `ListTerminals` | All of them, with title, whether something runs and its name, and how they ended |
| `LookAtTerminal` | Asks for what is new since the last answer. It is answered as soon as there is something, so an app always has one of these waiting. It also carries the size, and how many past lines a new look should bring |
| `TypeInTerminal` | Bytes from keys, a paste or the mouse. Never logged |
| `CloseTerminal` | Ends the shell and all it started, and forgets the terminal |

The event `TerminalsChanged` says that the list is worth reading again. `Status` says how many programs run in terminals.

- **One screen at a time.** A slow connection gets fewer screens and never a queue. The app's other commands don't wait for a look.
- **A program that prints too much waits.** After 1 MB that nobody has seen, the server stops reading until it can send again. An app that hasn't looked for 2 seconds no longer counts, and without an app the server goes on reading, or a build would stand still.
- **Several apps** can look at the same terminal. The size is that of the app that typed last.
- **After a lost connection** the app looks anew and gets the whole screen.

### Limits

Each is a setting, except where marked.

| Limit | Default |
|---|---|
| Lines of the past | 5,000 for each terminal, at most 100,000 |
| Terminals at once | 20, at most 50. Up to 20 ended ones are remembered |
| Screens a second | 60, fixed |
| One message | 256 KB, fixed. A larger change is sent in parts |
| Holding back the picture on a program's request | 1 second, fixed. Otherwise a program could freeze the screen for good |
| Title | 200 characters, no control or direction characters, fixed |
| Pictures | none, fixed |

### What remains when the app closes

- **The app closes or the connection breaks:** the program goes on. The next app gets the screen at once.
- **A running program keeps the server alive**, as a reply does, and is never ended because nobody is there.
- **A shell that only waits at its prompt is ended** when no app is connected for the server's usual idle time. The terminal settings can give another time, or never. It counts as waiting when it is alone in its session, it reads keys itself as shells do at the prompt, and nothing was typed or printed for 2 seconds. A shell that doesn't edit its line, such as `dash`, always counts as work.
- **The server stops, is replaced by a new version, or crashes:** its terminals end. The next server still lists them with the reason, so that the app can say so. "Stop after the replies" waits for replies only. The app names what still runs before it asks for that, and before it updates a server or removes a project.
- **Past output is only in memory** and is gone with the server. On disk are only the list of terminals and how they ended.

### Steps

Each can be merged by itself.

1. **Done. Keep a screen.** Move `screen.blood` and its tests into a new package `terminals`: limit of 0 for pictures, clean titles, 1 second for held pictures, compressing when idle, large changes in parts.
2. **Done. Run a program.** Open, type, size and close in the server, with the watcher. Tests with stop, kill and crash.
3. **Done. Protocol** with the feature `terminal`, several apps, reconnecting, and `past`. Test it with the stand-in SSH.
4. **Done. One terminal in the app** below the conversation: keys, paste with its question, copy, colours from our look. Only four of `ui.terminal`'s requests are carried out: send bytes, change the size, copy what you selected, and paste.
5. **Done. Tabs**, titles, ended terminals, reopening, and the settings.
6. **Search, links and "put into message".** Links are found in the visible text only, and open after a click with ⌘, showing the full address.
7. **One command with live output**, on the same base.
8. **Linux**, by the user: leftovers, `vim`, `top` and the size of the program.

### The server part

Built on 2026-12-25 in `packages/terminals`, `packages/server/terminals.blood` and `packages/tools/watcher.blood`.

| Question | Answer |
|---|---|
| Size of the server | 5.34 MB to 6.59 MB on Apple Silicon, and 7.28 MB together with other harnesses and files. Intel Mac 7.73 MB, Linux 7.66 MB (Intel) and 6.46 MB (ARM). The limit is 10 MB |
| Memory without a terminal | 1,073 KB, the same as before |
| Memory with terminals | about 0.4 MB for each. 2.3 MB for the whole server with one full past of 5,000 long lines, and 1.9 MB after closing it |
| The watcher | nothing while there is no terminal, because it doesn't run then. Otherwise one process of about 0.95 MB for all of them, which sleeps |
| `yes` in three terminals | an app that looked at all three got an answer to another command within 6 ms, and a reply arrived whole |

Commands and harness programs have a record on disk instead, and the next server ends what is left of them. Both use the same rules for ending, in `packages/tools/processes.blood`.

**The watcher** is our server program, started again with the argument `watch`. It gets only the numbers and start times of the shells, no variables and no folder. When the server is gone, it ends what is left in their sessions, then itself. It leaves a session alone if its number belongs to someone else by now. It isn't tied to terminals. If someone ends the watcher itself, the server starts another one the next time it does anything. Until then a crash would leave programs behind.

**What a program of the same user can do:** read and write the server's socket, and write to the terminal's device. That is so for every terminal program. A model's commands run as this user too, so the promise that a model can't use your terminal holds for its tools, but not against a command that you allow. Only a [sandbox](later.md#a-sandbox-for-commands) would change that.

**Not tested:** Linux. The programs for Linux and Intel Macs were built but not started.

### The app part

Built on 2026-12-26 in `packages/app/terminals`.

| What | Mac | Linux |
|---|---|---|
| To the terminal, and back to the message box | ⌘J | Ctrl+Shift+J |
| Show or hide all | ⌘⇧J | Ctrl+Alt+J |
| New terminal | ⌘⇧T | Ctrl+Shift+T |
| Next, previous | ⌥⌘→, ⌥⌘← | Ctrl+Shift+Page Down, Page Up |

- **Keys.** With ⌘, a key is the app's. Everything else belongs to the terminal while the keyboard is in it. On Linux the app has no key of its own like ⌘, so there Ctrl with a letter goes to the program, and the app's shortcuts work outside the terminal.
- **⌘C** copies a selection. Ctrl+C always reaches the program.
- **Pasting several lines** asks first, because each could run at once. A setting turns that off.
- **Closing** asks only if a program runs, and names it. So do removing the project, stopping the server and updating it. For another computer the question names that one too. Quitting the app needs no question, because a running program keeps the server running.
- **A shell that you leave**, with `exit` or Ctrl+D, takes its tab with it. So does one that ends without an error while you look at it. Every other end stays to be read, with the reason.
- **Nothing that a server sends is carried out.** The app only draws. Text goes to the clipboard, and keys to the program, only after the user's own action. The app itself starts no program for this and opens no connection.
- **The panel** never makes the message box disappear. Its height is remembered, and so is whether it is open. An app that starts shows what is there and opens nothing new.
- **What it costs.** The app grows from 8.20 to 9.79 MB. In five starts each on this Mac, the time to start and end stayed near a tenth of a second (108 ms before, 133 ms after, within the noise), and memory with the example data was 116 MB both times.
- **Colours** are those of our two themes. Two greys of `ui.terminal` were too close to our backgrounds and are changed.

### What isn't solved

- **`ui.terminal` brings more than we need:** `http`, `pty`, C code, and permission in the manifest for network, files and processes. We use only its drawing and input.
- **Links that a program hides behind other text** aren't passed on. Neither are pictures, a line above text, and colours that a program redefines.
- **Copying a long line** that goes over several rows can give a line break in between, since the app's copy doesn't always know that they belong together.
- **Nepali is drawn right but with gaps**, because each cell has a fixed width. While you type, `zsh` itself shows vowel signs as `<0947>`.
- **Option as Alt** on a Mac isn't offered. Option types the characters of your keyboard, as in Terminal.
- **Not tried:** a real window with a real keyboard and input method, the mouse in programs, Linux, Intel Macs, and a slow or lossy network.

## Order

1. Seeing files, then changing them. It needs little that is new.
2. The terminal, in the [steps above](#steps). The experiment is done.
3. A better editor, as far as you miss it. For large changes, "Open in editor" stays the way.

It comes after the [small features](small-features.md) and the screens for [remote servers](phase-2.md). Seeing files can be built at the same time as [other harnesses](harnesses.md), since it touches other code. The [sandbox](later.md#a-sandbox-for-commands) doesn't apply to your own terminal.
