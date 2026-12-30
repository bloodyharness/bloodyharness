# Client and server

Status: the server and the `connect` bridge are built in `packages/server`. The client is in `packages/client`. Tested on macOS, with stand-in providers. Remote machines use the same server, and [their screens](../phases/phase-2.md) are built. SDKs come later.

## Who owns what

| Server | App |
|---|---|
| Threads and messages | Window and view state, including which thread is open |
| Provider settings and API keys | Which servers it knows about |
| Calls to LLM providers | Which one is shown |
| Unsent draft text, once you pause | What you are typing right now |
| Projects, file tools, commands | How the app looks |

So work continues when you switch threads, close the window or lose the connection.

## The connection

The client and server exchange **JSON messages, one per line, over any two-way byte stream**. The messages follow JSON-RPC 2.0: commands get a response, and events are notifications. One stream carries everything, for all threads.

Because it needs only a byte stream, the same protocol works everywhere:

| Where the server is | How the client reaches it |
|---|---|
| This Mac | Unix socket at `.bloodyharness/run/server.sock` |
| LAN machine or cloud VM | `ssh host bloodyharness-server connect` |
| Behind other machines | SSH through each one (below) |
| Inside an SDK | Socket, or `bloodyharness-server connect` as a child process |
| Any of these, from a browser | WebSocket through a small gateway (later, below) |

A **Unix socket** is a file that two programs on the same machine use to talk, like a private phone line. It opens no network port. Only your user can use it (`0600`).

**Options.** Both programs know `--version` and `--help`. A word that they don't know ends them with a message and status 2, before a window, a folder or a server exists. `packages/desktop/options.blood` and `refusal` in `packages/server/server.blood` decide that.

**`bloodyharness-server connect`** is a small bridge in the same program. It starts the server if needed, then passes bytes between its own input/output and the socket. Anything that can run a command on a machine can therefore reach the server there.

Socket paths have a length limit of about 100 characters. If the path is too long, `socket_path` in `packages/protocol` gives a short one in `/tmp/bloodyharness-<uid>/`, a folder only you can open. The app, the server and `connect` all use that one function. Whoever starts a server checks the folder first and says what is wrong with it, because a server in the background has nobody to tell. Some systems empty `/tmp`, so the server looks every 5 seconds whether its socket is still there, and makes a new one if not. Both sides also check that the other belongs to the same user. The server refuses programs that a model runs, see [the hurdle](../phases/harnesses.md#the-server).

The exact messages are in `packages/protocol`.

**Commands:** list, create, open, rename and delete threads; send, stop and retry; list, save, delete, test and sync providers; edit models; restore a damaged file; server status and shutdown.

**Events:** reply started, text added, part set, reply finished, thread changed or deleted, accounts changed, server stopping, reload.

- A message is a list of **parts**: text or reasoning. Text arrives in pieces. Any other part arrives whole.
- A message carries why it ended: complete, output limit or refusal. The app shows a note under the last two. A failure carries its kind and, if the provider says so, how many seconds to wait.
- Sending or retrying is answered with the IDs of the message and the reply. The reply-started event carries both messages, and the ID of a reply it replaces, so a second window shows the same.
- What an adapter keeps for itself in a part (`extra`) never leaves the server.
- Before it stops, the server says why: asked to, idle, or a signal from the system. After "asked to", no client starts it again by itself.

A malformed or oversized message gets an error reply. It never ends the server.

## Reaching machine-3 through machine-1 and machine-2

Two ways, both using the normal `ssh` program and your `~/.ssh/config`:

```sh
# Your Mac holds the login for every machine. Preferred.
ssh -J machine-1,machine-2 machine-3 bloodyharness-server connect

# Each machine holds the login for the next one.
ssh machine-1 ssh machine-2 ssh machine-3 bloodyharness-server connect
```

With the first, the machines in the middle only pass along encrypted traffic. With the second, they could read it, so use it only with machines you trust. In both cases only machine-3 needs our server.

A saved server is a name plus how to reach it: this machine, an SSH host with optional hops, or a custom command for anything else (containers, cloud tools). The custom command runs on your machine, so it can only come from your own settings.

The bridge has been tested through three nested shells on a Mac: 18 ms to connect and get a reply, then 0.02 ms per message. Over real SSH it was tested with up to two jumps, but only on one Mac. On a real network the delay will dominate.

We don't open a network port. Without SSH that would need our own login and encryption, and Blood's TLS [isn't audited](../reference/blood-capabilities.md).

### Staying in sync

- Events carry a server-wide sequence number.
- Opening a thread returns its content so far, including any unfinished reply, and the sequence number it is current to. The client then applies only later events.
- If a client sees a gap or reconnects, it fetches the open thread and thread list again. The server doesn't keep an event history.

The server keeps a limited queue per client. If a client falls too far behind, the server drops its queue and tells it to reload, so one slow connection can't use up memory or delay others. An answer over 16 MiB is replaced by an error, and an event by a reload.

## Running in the background

See [decision 0007](../decisions/0007-server-lifecycle.md).

1. The client tries the socket. If nothing answers, it starts the server as a detached process and connects.
2. Closing the app doesn't stop active replies. They finish and are saved.
3. What happens once no client is connected and no work is active is a setting:

| Setting | Effect |
|---|---|
| `after_idle` (default) | Exit after `idle_minutes`, 10 by default |
| `immediately` | Exit as soon as the last client leaves and active replies finish |
| `never` | Keep running |

A program that runs in a terminal counts as work. A shell that only waits doesn't.

**Stop server now** in Settings stops everything, saving partial replies. `Shutdown` can also wait: with `WhenQuiet` active replies finish first, and new ones are refused. With `replaced`, another version is about to take the server's place: the clients hear that and connect again by themselves. After any other stop that was asked for, a client only comes back when there is a command for the server.

Also needed:

- **Two apps starting at once:** the lock on the data folder lets only one server win. The other exits with status 3 and both apps connect to the winner.
- **Left-over socket file after a crash:** whoever holds the lock removes it.
- **Version mismatch after an upgrade:** the server always answers the greeting with its own version, even to an app of another one. The app then says which one to update, and keeps trying. Until versions match, the server accepts only `Shutdown` and sends no events. To an app that greets it with its own version it also tells its status, and the app does that before it [updates a server on another machine](../phases/one-list.md#keeping-our-server-up-to-date), or the one on this computer, by itself.
- **Server crash:** the app shows it, starts the server again and reloads. See [concurrency](concurrency.md).
- **Clean shutdown** on Ctrl-C or a system stop: save partial replies, then exit, within about 0.3 seconds even if a provider doesn't let go. Connection tests and model syncs are cancelled. If saving itself hangs, the server gives up after 5 seconds.

Starting at login through launchd or systemd is for later. It matters most on remote machines.

## What the client promises the app

- Each command gets one answer or one failure. **Nothing is sent twice**, because the server may already have done it.
- A command sent while disconnected waits for the current or next attempt to connect. If that fails, it fails with "Not sent".
- If the connection drops before an answer, the command fails as `Unanswered`: it may or may not have been done. That is no refusal. A command that was never given to a server fails as `Unreachable`, so that one wasn't done.
- **Messages carry an ID that the app made.** After connecting again, the app looks for it in the thread, its queue and its versions. A message that is there needs nothing more. One that isn't goes back into the message box, once. If it arrives even later, out of what a broken line still held, it goes from the box again, unless the text was changed. The server takes each ID once, so sending the same message again does no harm. A server that doesn't list `message-ids` is searched for the text instead.
- What else was asked for just then isn't sent again. The app loads everything anew, and says to check whether the last thing was done. Saving a file is the exception: it is sent again, because the server compares first.
- It reconnects after 0.25 seconds, then waits longer each time, up to 5 seconds. After "Stop server now" it starts a server only when there is a new command.
- If the app doesn't collect events for a while, they are replaced by one `Reload`. Answers are always kept.
- It looks for `bloodyharness-server` beside the app, then on the `PATH`. `BLOODYHARNESS_SERVER` overrides both.
- Started from Finder, the app tells the server to ask your login shell for its `PATH`. Neither the window nor the list of threads waits for that. See [where programs are looked for](#where-programs-are-looked-for).

The app starts `ssh` with `ServerAliveInterval=15` and `ServerAliveCountMax=2`, so a dead link is noticed after about 45 seconds: `ssh` asks after 15 and 30 seconds of silence, and gives up when it would ask a third time. With a command of your own, that is up to the command.

### Where programs are looked for

One rule for commands of models, terminals, sign-in programs and other harnesses, in `packages/tools/search_path.blood`. It is the server's `PATH`, and what it starts gets the same one. In order, and nothing twice:

1. **What a terminal has.** A server started in a terminal has that already. The app started from Finder, and `connect` through SSH, have only the system's folders. So they start the server with `BLOODYHARNESS_ASK_SHELL`, and it asks the login shell on its machine, for at most 5 seconds. It does so when something first needs a program, once, and only that waits for the answer: a command, a terminal, a sign-in program, a harness or the list of known harnesses. The app asks by itself for its own `ssh` and for editors. `BLOODYHARNESS_ASKS_PATH` is set meanwhile, so you can skip slow parts of your shell's files. No other variables are taken over.
2. **What only the `PATH` of the app or of `connect` has.** It comes second, because it begins with the system's folders. Otherwise `git` or `python3` could be another program than in your terminal.
3. **The usual folders of installers,** which the server adds itself however it was started: `~/.local/bin`, `~/.opencode/bin`, `~/.cargo/bin`, those of npm (also with `nvm`), Bun, Volta, pnpm and Homebrew, and the system's.

If the shell gives no answer, because it fails or hangs, the usual folders have to do. Nobody waits for it a second time until a program is missed: then the error says that the shell didn't answer and why, and the next message or command asks it again. Until it has answered, the page where a harness is added says "Not found" instead of "Not installed", with the reason and "Look again". The app fetches that list anew after every reply, so it corrects itself.

It is made once for each server. A folder that is new since then, such as one for another version of Node, counts after a restart. A harness entry with a `PATH` of its own uses only that. A shell in a terminal reads its own files besides.

### How fast it starts

Measured on 2026-12-27 on a busy Mac (load 13 to 22), with release builds in a temporary folder, from the start of the app until the window is open with its list, in ms. Each is the middle one of three to six starts, and of two for the shell that hangs.

| | Before | Now |
|---|---|---|
| 28 threads, no server running | 958 | 257 |
| 28 threads, server running | 707 | 216 |
| 1,000 threads, no server running | 783 | 253 |
| 1,000 threads, server running | 1,010 | 308 |
| A machine in the list that doesn't answer | 702 | 302 |
| A login shell that hangs | 5,230 | 260 |
| `connect` without a server, until `hello` | 464 | 18 |

- **The login shell took the time:** some 265 ms here, up to 600. Its limit of 5 seconds was added to every start if it hung. Now it is asked beside everything else.
- **macOS looks at each new copy of a program when it first starts:** 0.35 to 0.6 s each for the app and the server, once 1.5 s, and only the first time. We can't avoid that. For the app there is no window yet. For the server the window is there and the list says "Reading your threads…".
- **Most of the rest is the window itself,** some 200 ms from macOS and `ui`.
- **What must not come back:** waiting in long steps, or for another program, before the first answer. Two tests in `packages/e2e/bridge_tests.blood` fail then, and one in `packages/client/fleet_tests.blood` when `ssh` keeps this computer's own server waiting.
- Quitting within the first 5 seconds while the shell hangs closes the window at once. The process ends when the shell's time is over.

### Several servers

- **`protocol.Servers`** is what the app uses to list, save, connect, test and install servers. Its `send` and `receive` carry the commands and events of one server, chosen by its ID.
- **`protocol.At(id)`** makes a `protocol.Harness` for one server from that. So the screens don't know that there is more than one.
- **`client.Fleet`** does the work, in one task and one more for each connection, test and installation.
- **A request is noted before its task starts.** A task may begin much later than `fork`. A stop that came in between was once forgotten, and the app then waited forever when closing.
- **One list shows all of them.** Every machine has its own `app.State` (a `Room`). Rows are keyed `server/…`, and what a click in one does is wrapped in `Msg.In`, so it reaches that machine even while another is shown. IDs may be equal on two machines.
- **Nothing is asked at the start.** Only a click lets a connection ask for a password or show a fingerprint.
- **Every answer goes back to the server that asked:** a saved file, pasted text, a timer or a click on a notification. A notification's ID is `server/thread`.
- **A path from another machine is never opened here.** "Show in Finder" and "Open in editor" are only for the server on this computer.
- **Nothing meant for one address goes to another.** After a change of the address, what the old connection still had is thrown away and the screens start afresh.

## Size and speed

The server ships in SDKs and runs on remote machines, so small and instant are requirements.

| | Limit | Measured on an Apple Silicon Mac |
|---|---|---|
| Program size, for each system | 10 MB, which is 10,000,000 bytes, raised by the user from 5 MB | 9.0 MB for Linux on x86-64, and 7.8 MB for a Mac with Apple Silicon ([each system](#the-size-today)) |
| Memory when idle | 20 MB | 3 MB, or 6 MB with 1,000 threads |
| Launch to first reply, with 1,000 saved threads | 100 ms | 12 ms, or 54 ms on the very first run |

Idle CPU use was too small to measure over 20 seconds. The threads in this test were small and empty.

The server is built for size (`--opt s`). On 2026-12-26, with the reading of changes in it:

| Bytes | As before | `--opt s`, used | `--opt z` |
|---|---|---|---|
| macOS, Apple Silicon | 8,954,788 | 7,830,208 | 7,080,592 |
| macOS, Intel (`--lto full`) | 10,718,800 | 8,713,024 | 8,378,576 |
| Linux, Intel | 10,435,272 | 8,846,152 | 8,610,824 |
| Linux, ARM | 8,779,688 | 7,624,232 | not measured |

On Apple Silicon, `--opt s` was within 6 % for opening a thread of 25 MB, for 2,000 small commands and for the changes of 100,000 files, and took 3 ms more to launch. `--opt z` was 24 % slower with the large thread. `--lto full` was 8 % slower there on that day, so it was kept back until 2026-12-27, see [below](#the-size-today). `--strip-blame` would save 1,033,096, but a crash would no longer say where it happened, so we don't use it. `scripts/build-servers.sh` fails if one of the four programs is over the limit.

On 2026-12-27, reading JSON with [shared code](json.md) took 1,145,728 bytes off the server for Linux on x86-64, from 9,560,456 to 8,414,728. Measured anew after that, `--lto full` saves 428,400 more there and 544,624 on Apple Silicon. Building took 77 s instead of 21 to 59. In two runs each on Apple Silicon it was no longer slower with a thread of 26.6 MB (125 to 130 ms, 126 to 135 without it).

[MCP servers](../phases/mcp.md) took 884,416 bytes on the same day, from 8,760,968 to 9,645,384 for Linux on x86-64: 393,728 for speaking to them, and the rest for pictures, the sandbox and what projects offer. With the repairs after the second look, and the settings of the same day, it had 9,857,992, so 142,008 bytes were left. Reading every kind of picture would have taken 799,104 more.

Later on 2026-12-27, four things that the server had many times over became one each. Measured one after the other for Linux on x86-64, with `--lto full`, from 9,171,480 to 8,829,208 bytes:

| What | Bytes less |
|---|---|
| One reader for each type | 21,376 |
| The first mistake is kept [while reading](json.md) instead of handed up through each reader | 144,384 |
| Shared code for sorting and for loading files of the store | 166,272 |
| One place that makes BLAKE3 hashes, `protocol.hash_of` | 10,240 |

Without `--lto full` that was 9,641,288 to 9,276,424. With the MCP repairs it went from 9,857,992 to 9,477,512.

### The size today

Since the evening of 2026-12-27, all servers are built with `--lto full`, by `scripts/build-servers.sh` and `scripts/build.sh`:

| Bytes | Without | `--lto full`, used | Left of 10,000,000 |
|---|---|---|---|
| macOS, Apple Silicon | 8,362,396 | 7,766,077 | 2,233,923 |
| macOS, Intel | can't be built | 9,310,160 | 689,840 |
| Linux, Intel | 9,477,512 | 9,008,408 | 991,592 |
| Linux, ARM | 8,080,680 | 7,616,848 | 2,383,152 |

- **Speed:** no clear difference on Apple Silicon with a thread of 15.5 MB, in two rounds each. Opening it took 189 and 191 ms (179 and 191 without), 2,000 commands 388 and 405 ms (358 and 412), and a launch 13 and 18 ms (20 and 11). Linux wasn't measured.
- **Building again after a small change** takes 44 to 61 s for each system instead of about 14, because Blood then can't reuse the parts that stayed the same. `scripts/check.sh` builds only the server for this computer, so it takes about half a minute longer.

**What could still be saved** for Linux on x86-64: packing the past of terminals about 126,000, folding equal functions (`--icf=all`) about 70,000, and SHA-256 for BLAKE3 about 80,000, but that changes hashes that are stored. WebP wasn't measured.

To stay inside them: no UI, image or font code in the server; a reason for every new dependency; and no slow work before the first reply, such as model sync or reading full threads.

## Rules to follow from the start

1. The server creates all IDs.
2. API keys go in but never come back out. Clients only learn whether a key is set.
3. Any path in a command means a path on the server's machine.
4. The protocol has a version. Within a version, only add commands, optional fields and kinds of events that older clients can do without: a client skips an event whose name it doesn't know. Everything else that the server sends raises the version, such as a new reply or a new value inside an event, because an older client can't read that message at all. `hello`, `server.status` and `server.shutdown` never change except for optional fields, so any two versions can talk about upgrading.
5. Clients must cope with slow, failed and dropped connections.

## Programs for other machines

`scripts/build-servers.sh` builds the servers into `build/servers/`: on a Mac for both kinds of Mac and of Linux, and on Linux the two for Linux. With `changed` it builds only if something in them has changed. `programs.json` there has the version with the [number of the build](../phases/one-list.md#keeping-our-server-up-to-date), size and SHA-256 of each. The app looks for that folder beside itself, or in the resources of the macOS app, and sends only a program that matches the list.

**A released app has only the list.** `scripts/release.sh` puts the address of the app's own release into it as `from`, and the programs lie there as files of their own. Once the user has said yes to installing, or when the app updates a server by itself, the other machine downloads the one it needs with its own `curl`. If it has no `curl` or can't reach the release, the app downloads the program and sends it through SSH. Either way only exactly the bytes in the list are taken, so neither GitHub nor anybody between can give it another program. It never asks for the latest release, because the server has to fit this app.

- What the app itself downloaded stays in `server-programs/` in the app's own folder, under its SHA-256, and is checked again each time. Programs of other versions are taken out there.
- The download goes through [the system's `curl`](../decisions/0014-system-curl.md). Only one of the two computers needs internet for it. A program that is already on the computer of the app is always sent from there.
- While it downloads, the other machine says every second how much has arrived. One that says nothing for a minute is given up on.
- Without internet: put the programs from the release beside `programs.json`, or into another folder with that list and name it in `BLOODYHARNESS_SERVERS`.
- Builds of our own, such as `build/latest/` and what `scripts/install-dev.sh` installs, have the programs beside the list, since those are in no release.
- An app without a list sends its own server to machines with the same system. On Linux that one needs a C library as new as the one here. A machine that can't start it keeps what it has.

After adding a C function to a package of the server, run `scripts/build-servers.sh`. Checking types for Linux doesn't show that musl lacks a function: musl 1.2.5 has no `renameat2`, so `packages/tools/rename_linux.c` calls the kernel itself. To look without building: `nm build/linux-parts/x86_64/usr/lib/libc.a | grep -w NAME`.

Handing the Linux programs to others needs the licence texts of musl (MIT) and compiler-rt (Apache 2 with the LLVM exception).

`scripts/server-build.sh` makes that number. It must never get smaller. Whoever takes a package out of what counts, or rewrites the history, adds as much to `more` there.

## A server without its data

If its data folder [isn't there](storage.md#when-the-data-folder-isnt-there), a server still answers, with the folder and what is wrong in `Welcome.no_data`. It then takes only the commands for its settings, status, end and list of folders, and `UseDataFolder`, and refuses the others with the reason. `UseDataFolder` looks again, takes another folder, or begins anew in the empty one. After that, and when the folder comes back by itself, the server closes all connections and begins again in the same process, so clients connect again at once.

The app shows a page with **Try again**, **Choose another folder…** and **Begin with an empty folder there**. This works the same for this computer, a remote machine and a container. For the rest of the app it counts as a lost connection. An older app doesn't know `no_data` and shows the server's refusals.

## What a server can do

`Welcome.features` lists what a server can do beyond the basics. The names are in `packages/protocol/features.blood`. The app hides what isn't listed, and ignores names it doesn't know. So a new group of commands gets a name there, and doesn't need a new protocol version.

**Long answers come in pieces.** Search and exports start with an empty `from`. Each answer has a `next` for the following piece, until it has none. To cancel, stop asking. A piece of a search without results isn't the end.

**Drafts** are sent to the server after a short pause, so every window has them. Each window makes up a name for itself, the `writer`, and ignores changes that carry it. The app sends a draft 0.8 seconds after the last key, at the latest after 5 seconds of steady typing, and at once when you leave the thread or close the window. A draft from another window never replaces what was typed here in the last 3 seconds. After that, the last one to type wins.

A draft also says where the places of a saved prompt are that are still to be filled in, as positions in bytes. So another `{{topic}}` in the text, such as in pasted code, is only text and is sent as it is. The app leaves out a position where no place begins, for example after an older app has changed the text.

**`Reload`** means that any event may be missing, also the end of a reply. A server drops events when more than 1 MB waits for a client that reads too slowly. The client then loads the thread list and its open thread again. Answers to commands are never dropped.

## Compacting

The design is in [compacting](../phases/compacting.md). A server that can do it lists `compact`.

- `CompactNow` is answered at once. The event `Compacting` says when it begins and ends, and why nothing came of it. While it runs, the thread counts as working. `StopReply` ends it.
- `Compacted` brings a new mark for one message. A mark holds the summary and the tokens before and after. It stands before a part of its message, or after all of them.
- The server compacts by itself in the middle of a reply, too. The same events come then.
- `Error.is_full` says that the thread is full and that `CompactNow` can help.
- A thread of a harness is refused: the harness compacts it by itself.
- Usage records say in `purpose` whether a request was for a reply, a summary or a title. The CSV export has it in the last column.

## Titles

A thread is called by the start of its first message. If the user chose a model for titles, the server asks it once, after the first reply that ended well. A server that can do it lists `titles`, and `Settings.titles` says which model.

- The model gets the user's first message and that reply, each cut to a short length, and nothing about tools. The request runs beside the thread, so the next message doesn't wait for it.
- `Thread.title_by` says who a title is from. The user's always stays. One from the harness of a thread comes before a model's. Threads from before this was kept count as titled by the user.
- If the request fails or brings nothing usable, the title stays as it is. It isn't tried again.
- The threads of a harness are left out unless `harnesses` is on, because their content would go to another provider. The server's harness code hands over a title with `Core.take_harness_title`.
- Requests beside a conversation all go through `packages/server/beside.blood`, which also writes their usage records.
- **A new purpose of a request never goes into `Purpose`.** Its name goes into `newer`, beside `Reply`, so that an app from before shows it with the replies. An app reads a purpose or kind of provider that it doesn't know as `Other` or `Custom`, instead of showing no report.

## Names that only the other side knows

Every list may grow. In an event or an answer, a name that the app doesn't know becomes the nearest one that it does, and a kind of part becomes `PartBody.Other`, so one new name costs no message. The table is `packages/protocol/newer.blood`.

**A command is the exception.** A server refuses one with a name that it doesn't know, because it can't do what it doesn't understand. So an app sends a new name only to a server that lists the feature.

**What isn't solved:** an older app that changes the settings of a newer server sends all of them, with the nearest name in place of the new one. For permissions that is the strictest.

## Files in messages

A server that takes them lists `attachments`. `StartAttachment`, `AttachmentPiece` and `EndAttachment` send a file, one piece of at most 1 MB after the other, and messages, the queue and drafts name it by its ID. A window that lost its connection starts again with the same hash and hears how much is there. Whoever changes a draft without knowing about files leaves `attachments` out, and they stay. See [the design](../phases/attachments.md).

`pictures` means that some of them may be PNG or JPEG. The app makes them small enough and says so in `StartAttachment`, and the server checks the start and end of the file, its size and its kind without decoding it. `ModelInfo.sees` and `ModelSettings.sees` say whether a model takes them, and `Error.is_blind` that the provider refused them for that reason.

## Two windows and the settings

`SaveSettings` has all settings, and can carry `was`: those that the app started from. The server then takes over only what differs between the two, and keeps the rest as it is by now, so two windows don't undo each other's changes. If both changed the same setting, the later one counts, and the other window learns of it from `SettingsChanged`. A list is one setting. So are the permissions, and a model with its account, because half of each could be something that nobody chose. `merge_settings` in `packages/protocol/merging.blood` does it.

- **An older app** sends no `was`. All that it sends counts, as before.
- **An older server** skips `was` and takes over all it gets. So two windows can still undo each other there.

A new setting needs a line in `merge_settings`. A test fails until it has one.

## Your own instructions

They exist for everything (in Settings), for a model, a project and a thread. The model gets them in that order after our own text about tools, so the more special ones come last. Each can hold 64 KB.

- A change counts from the next reply. A running reply keeps what it began with.
- A reply that paused after many steps can't go on after a change. It can be tried again.
- Settings has the ones for everything and for a model. The menus of a project and a thread have theirs.
- An app leaves them out of `SaveSettings` unless you changed them there. Otherwise it could undo a change from another window.
- Only the user writes them. Nothing from a project's files gets in by itself.

## Search and exports

A search reads the threads each time, without an index. With 1,000 threads of 45 KB it takes 0.2 to 0.5 seconds on a busy Mac, in pieces of under 50 ms, so replies aren't held up. It finds titles and messages in every version, without regard to capitals. Thinking and tool output aren't searched.

An export as Markdown has what you and the model said in the version shown, with a short line for each tool call. As JSON it has every version, thinking and tool output.

In both, keys stored in the app are replaced by `[hidden]`. Keys that come from environment variables or a command aren't recognised, nor stored keys shorter than 8 characters.

## Later: browsers

Blood's `ui.web` package can run our interface in a browser. A browser can't open a Unix socket or run SSH, so it needs a web connection.

We'll use a **WebSocket** and send exactly the same JSON messages through it. HTTP with SSE would also work, but it splits commands and events into separate channels and would need a second design.

```
browser ──WebSocket──► bloodyharness-web ──socket──► bloodyharness-server
```

`bloodyharness-web` is a separate small program that serves the page and passes messages along. The main server stays small and never opens a network port.

- **Safety:** any website you visit can try to reach a port on your machine. So the gateway is off unless started, listens on `127.0.0.1` only, needs a secret token, and accepts only its own page as the origin.
- **Remote machines:** forward the gateway's port with SSH. Opening it to a network would need audited encryption first.
- **Limits:** a browser can't start the server by itself, and can't set sign-in commands (see [providers](providers.md#sign-in)).

What phase 1 does to prepare: keeps `app` separate from `desktop`, and keeps message handling separate from the socket code.

## Later: SDKs

An SDK bundles or finds the server program, starts it with its own data folder, and exchanges lines of JSON. No HTTP library is needed in any language. Nothing to build now beyond keeping the protocol clean and documented.

## Later: projects and tools

- A project is a folder on a server. A thread may belong to one.
- Tools run on the server, so local and remote projects work the same way.
- Tools need permission rules and must be kept inside the project folder. That needs its own design first.
- Two threads working in the same project can overwrite each other's files. That design has to cover it.
- Settings found inside an opened project are untrusted. They must not redirect the data folder, change providers or grant permissions.

## Settings of one computer

`app/computer.json` belongs to the app, not to a server: the notification switches, the open thread and whether it opens again, the window's size and place, the editor, and for other machines which ones aren't connected at the start, aren't updated without a question, or couldn't be, and which containers get our server again without one. `app/containers/` has [which container each server was in the last time](../phases/containers.md#3-which-one-is-meant). `app/known/` has [what other machines had in their lists](../phases/one-list.md#machines-that-arent-there). The place counts from the lower left and is kept only on a Mac.
