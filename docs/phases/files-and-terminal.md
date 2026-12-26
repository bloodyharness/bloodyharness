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
- [ ] **Preview** (asked for on 2026-12-26): Markdown as a page, with a switch to its text; pictures; the pages of a PDF. What can't be shown says so and can be opened in another app.
- [ ] **Expand the panel** (asked for on 2026-12-26) over the conversation and back, by a button and a key, so that a project's files can be managed with room.

Every button, menu entry and key has a test that uses the mouse or keyboard where it is drawn. The first release of the panel had four buttons under another layer that took their clicks, and tests that sent the messages directly didn't notice.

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

**If that process is paused or killed with the server,** the next server ends what is left. For that, `terminals.json` names the shell and some of what runs in it, by number and start time. The server looks every 10 seconds whether one of them still runs, so a program that began in the last seconds before both were gone can stay.

**What other programs of yours can do.** This is so for every terminal on a Mac, and nothing in our code can change it:

- **They can read what you type, also a password,** and print something of their own on the screen. Both go through the terminal's device, which belongs to your user. We tried it: another program got some of the typed lines. They can't type for you there, the system refuses that.
- **They can use the server's socket,** as our app does. The server refuses the commands of our tools, harnesses, and all that they started, so a model can't list, read or type into your terminals that way. What it couldn't end of them stays refused as long as there is a note about it, also after a restart. Programs that you start in a terminal are yours, so they are let in.
- That refusal is a hurdle and not a boundary, see [the server's part of harnesses](harnesses.md#the-server). A command that you allow a model runs with your rights. Only a [sandbox](later.md#a-sandbox-for-commands) would change that.

**What can stay behind:**

- **A program that starts a session of its own,** as many servers do that go into the background. We don't see it. The terminal then counts as waiting, closing it asks nothing, and the program goes on, also after the server ended. The same is true for commands of a model.
- **If the clock of the Mac is set back** while a terminal runs and the server is then killed, a program whose shell has already ended may be spared. In doubt we end too little rather than something that isn't ours.

**What a hostile program can print:** nothing but text, styles, the cursor and a few modes reaches an app. Characters that turn a line around or hide in it are taken out, so a file name reads as what it is. Of what it can ask the terminal, eight questions get an answer, made only of digits and signs, so it can never have words of its own typed back. After it has ended, a shell may show a leftover such as `1;1R` at its prompt, as in every terminal.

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
- **The keyboard belongs to the terminal that you chose:** with a click, its tab, a key, or by opening it. When another one takes its place on the screen, because yours ended or because someone opened or closed one elsewhere, keys go nowhere, not even into the message box, and a line above the terminal says so. Otherwise half a password could end in the wrong shell. A click or ⌘J chooses.
- **What you type while a new terminal opens** waits for it. If it can't be opened, that is dropped.
- **A key that is held down** goes nowhere but where it was pressed, so a long Ctrl+D ends only one shell. Letters are the exception after a click into another terminal, because the system doesn't say that they are held.
- **What you paste** goes to the terminal in which you asked for it, whichever is shown by then.
- **Pasting several lines** asks first, because each could run at once. A setting turns that off.
- **Closing** asks only if a program runs, and names it. So do removing the project, stopping the server and updating it. For another computer the question names that one too. Quitting the app needs no question, because a running program keeps the server running.
- **A shell that you leave**, with `exit` or Ctrl+D, takes its tab with it. So does one that ends without an error while you look at it. Every other end stays to be read, with the reason.
- **Nothing that a server sends is carried out.** The app only draws. Text goes to the clipboard, and keys to the program, only after the user's own action. The app itself starts no program for this and opens no connection.
- **The panel** never makes the message box disappear. Its height is remembered, and so is whether it is open. An app that starts shows what is there and opens nothing new.
- **Expanded,** see below, the terminals have the whole height.
- **Search,** ⌘F (Ctrl+Shift+F on Linux), looks through all that the server kept, in capital and small letters alike. The newest place comes first. No key of the search reaches the program. While a program prints, the place you are at stays.
- **Links** open only with ⌘ and a click (Ctrl on Linux), or from the right-click menu, and only `http` and `https`. The whole address is shown first, with the site it leads to, and a note if that name has letters of other alphabets or means this computer instead of the server's. An address over 1,000 bytes, or one that goes on below the screen, doesn't open. A program can print any address, so there is no setting that leaves out the question.
- **The right-click menu** has Copy, Put into the message, Paste, Find, and the link that was clicked. A program that uses the mouse gets the click itself, unless Shift is held.
- **Put into the message** writes the selection as a block into the message box, and sends nothing. It asks first if the text may hold a key or a password: beginnings of well-known keys, names such as `token=`, private keys, and long words of mixed letters and digits. That is a guess. It can miss one, so look before you send. More than 100,000 bytes are refused.
- **What it costs.** The app grows from 8.20 to 9.79 MB. In five starts each on this Mac, the time to start and end stayed near a tenth of a second (108 ms before, 133 ms after, within the noise), and memory with the example data was 116 MB both times.
- **Colours** are those of our two themes. Two greys of `ui.terminal` were too close to our backgrounds and are changed.

### Expanding a panel

Built on 2026-12-26 in `packages/app/dividers.blood`, for files and terminals. A button beside the one that hides the panel, ⌘⇧M (Ctrl+Shift+M on Linux), and ⌘K.

- **The panel takes the conversation's place:** everything right of the thread list, and with the list hidden the whole window. The conversation is hidden, not closed: its message, its place and its reply stay. The same button, the key, Escape or the line at the panel's top bring it back, at the old width. The line leads to the message box. The button and the key leave the keyboard in the terminal that had it.
- **Escape** first does what it does nearer: it empties the search, or goes to the program in a terminal.
- **The line at the top** names the thread and says "Waits for your answer", "The reply is running", "The reply is finished" or "The reply failed". A reply that ends meanwhile counts as unread, also in the thread list, and is notified like one of another thread.
- **What needs the conversation brings it back:** adding a file or lines to the message, a new thread, finding in the thread, choosing the model or permissions, a notification, and choosing the open thread in the list. Opening the other panel does too.
- **Another thread** shows the same panel for its project. A thread without a project shows its conversation, and the panel is back in the next one that has a project. So it is remembered for the app, like the widths, also over a restart.
- **Files** stand beside the folders as soon as there is 460 points of room, also before one is open. The edge between them can be dragged, here and in a wide panel, and a double click resets it.

### What isn't solved

- **`ui.terminal` brings more than we need:** `http`, `pty`, C code, and permission in the manifest for network, files and processes. We use only its drawing and input.
- **Links that a program hides behind other text** aren't passed on, so ⌘-click does nothing there. Neither are pictures, a line above text, and colours that a program redefines.
- **Copying a long line** that goes over several rows can give a line break in between, since the app's copy doesn't always know that they belong together.
- **Nepali is drawn right but with gaps**, because each cell has a fixed width. While you type, `zsh` itself shows vowel signs as `<0947>`.
- **Option as Alt** on a Mac isn't offered. Option types the characters of your keyboard, as in Terminal.
- **Not tried:** a real window with a real keyboard and input method, the mouse in programs, Linux, Intel Macs, and a slow or lossy network.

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
- **Something unsaved:** your text stays, and a line above it says "This file changed on disk." with **Compare**, **Take the one on disk** and **Keep mine**. Taking the other one is one step of Undo, so your text isn't lost. Keeping yours allows the next save over exactly that version, not over a later one. Nothing is merged by itself. The comparison shows both texts in the place of your own, only for looking, and follows a newer change. More than 20,000 changed lines are shown as one replacement.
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

So files up to **4 MB** can be edited, as a setting. Larger ones say so, with "Open in editor" beside them. Not measured yet: long lines, input methods, and memory.

Measured in the finished panel on 2026-12-26, 200 keys in the middle of a C file, each with its colours and a new draw in the tests' window: 1.8 ms a key at 0.2 MB and 2.4 ms at 4 MB, with one key of 18 and 44 ms. Moving the caret takes 2 ms at both sizes.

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

## Managing files

All four steps are built.

- **New, rename, move, copy and delete** are in the menus, on keys and by dragging. A name that is taken is refused while you type it, and by the server again at the moment of doing it, so nothing is ever replaced.
- **Several rows** can be chosen with ⌘ and ⇧ and moved, copied or deleted together.
- **Delete** puts things into the Trash on this computer. If the Trash refuses, nothing is deleted and the panel says so. On a remote server it asks, with the number of files.
- **Deleting for good** takes only what the question was about. If a file was changed or replaced since, or a folder has a name in it that is new or has gone, nothing is deleted and the panel says so. New text in a file of the folder is no reason, or a folder with a growing log could never go. What is deleted first gets a name beside it (`NAME.being-deleted-1`), and then only the names that were counted go, one by one. So something that comes in at the last moment stays. If the server ends in between, the rest is found under that name, which says what it is. It isn't checked in a folder with more than 200,000 files, where the question says "more than".
- **Copies** keep permissions, but not dates or extended attributes.
- **Not tried yet:** the real Trash of macOS, and all of it on Linux.

## Preview

**Markdown** is laid out and drawn by the same code as a reply. A button above the file and ⇧⌘V switch between the text and the preview, and both stay at the same part of the file. It shows unsaved text too. Typing does nothing in it. Find goes back to the text. A setting opens Markdown files as a preview; it is off. Files over 1 MB have no preview, because all of it is laid out at once. In a release build, 0.85 MB open in 62 ms and scroll by a page in about 3 ms. Once in 200 pages it took 173 ms, probably because everything is laid out again when new characters get their real width.

Pictures that a Markdown file points to aren't loaded: one from the web would tell its owner that you opened the file.

### PDF: the design

Accepted on 2026-12-26. Built for macOS. The Linux part is written, and was only tested with programs that stand in for the real ones.

A PDF is the most dangerous file that the panel would open. It holds fonts, pictures and compressed data in many formats, and their readers have had many security holes. So these are the rules:

1. **Never in the server and never in the app's own process**, but in a small process that lives for one page and has a limit of time.
2. **That process may do nothing else:** no network, no writing, no starting programs, and no reading of your files. It gets the PDF through its input and gives points of colour back.
3. **No PDF library in our programs.** The system's own is used, and gets its security fixes with the system.

| | macOS | Linux |
|---|---|---|
| Who draws | CoreGraphics, part of the system | `pdftoppm` from poppler, if it is installed. `pdfinfo` from the same package gives the sizes |
| The process | Our app, started again with a hidden argument. It locks itself in before it reads the first byte | `pdftoppm`, started inside `bwrap` (bubblewrap) |
| Locked in by | The system's sandbox (`sandbox_init`: old and marked as deprecated, but still there) | `bwrap`: only the system's programs and fonts can be read, and there is no network |
| If something is missing | Doesn't happen | Says which package is missing, and offers to open the file outside. It never draws without the lock |
| New code | About 100 lines of C in `packages/system` | About 200 lines of C there. They start the programs, and read a list of sizes and a plain picture (PPM), never the PDF |

**In the panel:** one page after the other, scrolled like a text, with "Page 3 of 12". Only the pages in sight and the next one are drawn, one at a time, and a few are kept. The size follows the panel's width. A PDF with a password, a damaged one, one over 32 MB (the limit for pictures) and a page that takes over 10 seconds say so and offer to open the file outside. Selecting and searching its text come later, if at all.

**Remote servers:** the bytes come to the app in pieces, as for pictures, and are drawn on this computer. The server only has to send a PDF's bytes, which it did for pictures alone. An older app still says that the file isn't text.

**Other ways that were looked at:**

- **PDFium or MuPDF in the app:** the same on both systems, but a large library to build, ship and update for every security hole. MuPDF's licence (AGPL) is a question of its own.
- **`sips` or Quick Look on macOS:** no code, but only the first page.
- **Drawing on the server:** a hostile file would then be read beside your keys and projects, and each machine would need the tools.
- **Only "Open in another app":** a preview in the app was asked for, so this is only the way out where the preview can't.

**Measured on macOS, 2026-12-26:** CoreGraphics draws in this lock, and every sample gave exactly the same points as without it, also with fonts that aren't in the PDF. From inside, these were refused: files in the home folder, writing, the network, starting a program and a signal to the app. Fonts that a user installed only for themselves are replaced by similar ones.

| First page, 1600 points high | Drawing | Peak memory |
|---|---|---|
| A manual of 65 pages, 0.6 MB | 6 to 45 ms | 13 MB |
| 18 pages in Thai, 0.5 MB | 14 ms | 15 MB |
| 100,000 empty pages, 9.9 MB | 19 ms | 28 MB |
| Hostile: a picture of 400 million points in 0.4 MB | 554 ms | 1,614 MB |
| Hostile: forms in each other, a billion squares | ended after 10 s | |

The built app as the helper takes 30 to 130 ms for a page from start to end, and 13 to 34 MB.

So besides the 10 seconds there is a limit of **500 MB**. The app watches both from outside and ends the process, so they don't depend on it. Only one page is drawn at a time in a window, and a page that was scrolled away is given up. At most 10,000 pages are shown. Finding their sizes ends after 2 seconds, since it took 15 seconds in a file with 100,000 pages in one list. The other pages are then taken to be like the last one, and a page of another shape is fitted into that.

**On Linux** the app looks for the three programs only in the system's own folders, starts them without its variables and files, and lets them see `/usr`, the libraries and the fonts, but not `/home`, `/etc` as a whole or `/run`. The system itself keeps them to 500 MB, plus 300 MB for the libraries, since that limit counts reserved room as well. The 10 seconds are watched from outside. Finding the sizes doesn't stop after 2 seconds there, so a file with very many pages may say that it takes too long.

What can't be shown has **Show in Finder** (on Linux **Show its folder**), not "Open": the app never opens a project's file by its kind, because that could start something.

## Later

- **Pictures** larger than 32 million points aren't shown, and a PNG already above about 28 million, so that decoding never takes more than about 150 MB. Showing them would need decoding in strips.

## Order

1. Seeing files, then changing them. It needs little that is new.
2. The terminal, in the [steps above](#steps). The experiment is done.
3. A better editor, as far as you miss it. For large changes, "Open in editor" stays the way.

It comes after the [small features](small-features.md) and the screens for [remote servers](phase-2.md). Seeing files can be built at the same time as [other harnesses](harnesses.md), since it touches other code. The [sandbox](later.md#a-sandbox-for-commands) doesn't apply to your own terminal.
