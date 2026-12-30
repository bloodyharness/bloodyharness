# One list for all machines

Status: agreed, 2026-12-26. All five steps are built. It changes how [remote servers](phase-2.md) look, not how they are reached.

## What became different while building

- **The foot of the sidebar** keeps its status line ("2 of 3 connected") and has one more row, **Machines**. That opens a dialog over the window, not a page in Settings. ⌘K leads there too.
- **Settings** are those of one machine, and "For: … ▾" at the top names it. Another choice shows the same page of that machine. Closing Settings leads back to where you were. Notifications, updates and the look of the app are the same for all, so "For" isn't there.
- **Reports** has one "For: … ▾" for both Export and Delete, not a name on each. Choosing one machine in the filter chooses it there too. The Reports button in **Machines** opens the page with that filter set.
- **Adding up** happens in the app: each server counts its own records, and none learns of the others. What was read before a connection was lost still counts.
- **A search in messages** runs on each machine by itself, at most a few hundred matches from each. Matches of other machines stand below those of the shown one, with the machine's name.
- **A machine's name** in the list stands where + and ⋯ appear when you point at a project, so nothing moves.
- **The archive** of all machines is one list already in step 1.
- **The first connection** is not one dialog with three steps. The questions that already existed come in turn, with "Connecting to…" between them.
- **Cancel** before a new machine was reached once removes it again. An installation that has begun goes on.
- **Choosing several threads** stays on one machine.
- **"Nothing runs there"** means no reply and no program in a terminal. The app looks once a minute, and each look is a login.
- **An old server tells how busy it is** only to an app of its own version. So the app greets it a second time with that version, and sends nothing but `server.status`, which never changes. One that doesn't answer is left alone.
- **When the way there breaks** or a login needs you, that isn't a failed update. It begins again with the next connection, at most three times in a row. A failure is noted in `computer.json` with the version, so it isn't tried again after a restart either. Not noted is a failure where only the app lacked the server or the download didn't work: that is tried again after the next start.
- **Update now…** in the list first says what it stops.
- **The switches** "Updates our server there by itself" and "Connects when the app starts" are in **Machines**. "Remember the lists of other machines" is in Settings, **On this computer**.
- **The known lists** are written when a list has changed, at most every 30 seconds, on **Disconnect** and when the window closes. After a crash, the last half minute may be missing.
- **A harness that is found there** opens its filled-in form in that machine's Settings, with one click to save.

## Goal

In the user's words: use a remote machine right in a project, with some projects remote and some local, and never switch machines. How a machine is reached is asked while adding the project.

So **where a project lives is a property of the project**. There is one list, and no "current server" any more.

## What stays

- Every machine runs its own server with its own threads, accounts and settings. They don't know about each other.
- The app keeps one set of screens for each machine and all their connections at once. Choosing a thread shows the screens of its machine, which is what the server menu does today. Only the list, the start and the dialogs are new.
- [Decision 0012](../decisions/0012-system-ssh.md): only the system's `ssh`, a new machine is trusted only on purpose, a changed one never, and passwords stay in memory.
- With only this computer, nothing looks different, except for "Where is it?" when adding a project.

## The list

```
┌──────────────────────────────┐
│ ● ● ●  BloodyHarness      ▯  │
│ +  New thread                │
│ ▢  Add a project…            │
│ ⌕  Filter threads            │
│                              │
│ ⌄ Pinned                     │
│     Fix the parser           │
│ ⌄ Chats                      │   on this computer
│     Holiday ideas            │
│ ⌄ Chats on build-box         │   only if there are any
│     Compare two regexes      │
│ ⌄ website                    │   a local project: no name
│     New header             ● │
│ ⌄ api-server     build-box   │   connected
│     Slow query               │
│ ○ pi   Offline       Try now │   not connected: only this line
│ ──────────────────────────── │
│ ▤  Archived threads          │
│ ▥  Reports                   │
│ ⚙  Settings                  │
└──────────────────────────────┘
```

- **A remote project shows its machine's name**, small, at the end of its row. Its place is always kept, so `⋯` on hover moves nothing.
- **Connected is what one expects**, so it has no sign.
- **A machine that isn't connected takes one line**, since 2026-12-31: its name, its state in a few words, and the one thing to do, such as "Try now", "Log in…" or "Install…". Its projects and threads come back with the connection. A break of less than 10 seconds changes nothing, so that the list doesn't jump. One that the user disconnected has no line, only its place in Machines. A thread that is open stays open.
- **Projects stand in one order, the last used first**, wherever they are. The times come from each machine's own clock. One that lies in the future counts as now, so it stands beside what was just used. A clock that is far ahead can still keep its projects near the top, because servers don't tell their time.
- **Two projects with the same name** on two machines stay two projects.
- **Chats** without a project are grouped by machine only if another machine has some. Pinned threads of all machines stand together.
- **A machine without projects and chats isn't in the list**, only in Settings. If it was never read, for example because it wants a password, it has one row of its own with what to do.
- **What needs you stands in that line.** Nothing opens by itself.

The server menu, its shortcut and "Add a server…" go. The line about the connection at the bottom goes too: it returns only when this computer's own server has a problem.

### What covers which machines

| | Covers | How it says so |
|---|---|---|
| Filter, "Next thread" | All | |
| ⌘K: threads and projects | All | The machine's name behind each remote one |
| ⌘K: words in messages | All that are connected | "Not searched: pi, which isn't connected". A machine whose server is too old has a line of its own: "lab, which has an older server. Update it in Machines" |
| ⌘K: actions and models | The machine of the open thread | |
| Selecting several threads | All. Each machine gets its part | A failure names the machine |
| Archived threads | All, grouped by time | Names those that aren't connected or are too old, unless they were read before. Each row says its machine, until the pointer brings ⋯ |
| Unread marks | All, at the thread | |
| Notifications, number on the icon | All, as today | With "Show titles and text" on, the machine's name stands in the title |
| Reports | All added up, with a filter "Machine" | "Without pi, which isn't connected", or "which has an older server", as for the search. Accounts of two machines are never one line, even with the same name |
| Files and terminals | The machine of the open thread | |
| Export and delete in Reports | One machine, chosen first | The button names it |

### New thread

The project decides. **New thread** and ⌘N make a chat on this computer. With more than one machine, the page has "On: This computer ▾" to change that. Models, prompts, permissions and harnesses always come from the machine that is named there. The last model used is remembered for each machine, as today.

## Adding a project

"Open a folder…" becomes **Add a project…**. It is one dialog with a way back at each step.

```
┌─ Add a project ──────────────────────┐   ┌─ Another machine ────────────────────┐
│ Where is it?                         │   │ Address                              │
│                                      │   │ [me@192.168.1.20                   ] │
│  ▢ This computer                   › │   │ As you would type it after ssh.      │
│  ▢ build-box                       › │   │                                      │
│  ▢ pi           Needs your password› │   │ ▸ Key file, machines in between,     │
│  ─────────────────────────────────   │   │   or a command of your own           │
│  + Another machine…                › │   │ Name  [192.168.1.20                ] │
│                                      │   │                                      │
│                            [Cancel]  │   │ [Back]            [Cancel] [Connect] │
└──────────────────────────────────────┘   └──────────────────────────────────────┘

┌─ Connecting to 192.168.1.20 ─────────┐   ┌─ A folder on 192.168.1.20 ───────────┐
│ ✓ Reached                            │   │ [~/                                ] │
│ ✓ Logged in                          │   │  ▢ api-server                        │
│ • The server isn't there yet         │   │  ▢ website                           │
│                                      │   │                                      │
│ It runs Linux on x86-64. 5.0 MB go   │   │                                      │
│ to ~/.bloodyharness/bin there.       │   │                                      │
│                                      │   │                                      │
│ [Back]             [Cancel] [Install]│   │ [Back]        [Cancel] [Add project] │
└──────────────────────────────────────┘   └──────────────────────────────────────┘
```

- **With only this computer known**, the first step still asks, because otherwise nobody finds remote projects. Enter takes "This computer".
- **The second dialog has one field that matters.** The user doesn't have to know whether a key or a password is needed: connecting finds out. Whoever has a `.pem` file opens the line below it.
- **The third step holds everything that can come up**, in the same place: the fingerprint of a new machine (Enter means no), the password, installing after a yes, and every [problem](phase-2.md#when-it-does-not-connect) with its advice. "Test" isn't needed here. It stays in Settings.
- **The machine is saved when "Connect" is pressed**, since connecting and installing need that. Cancel before the first connection removes it again, so a typing mistake leaves nothing behind.
- **Closing during an installation** doesn't stop it, as today.
- A second project on the same machine goes from the first step right to the folder.

## Machines that aren't there

**At the start** the app draws the list as last known at once, and then connects to all machines side by side, without asking for anything. So the list is complete from the first moment and doesn't jump when machines come in one after the other. Nothing waits for a remote machine: not the window, not the local threads, not the other machines.

- Connecting starts the server there if it has ended. "Connect when the app starts" can be turned off for each machine, for example if your SSH agent asks you each time.
- A machine that needs a password says so in the list. The dialog comes only after **Log in…**, or after opening one of its threads.
- **Opening a thread** of a machine that isn't connected connects it. Until then, the page says what is happening. What was open since the app started stays readable.
- Such a thread has no message box to send from, but you can type, as today. Renaming, deleting and pinning wait for the connection, and their menu entries are grey.

**The last known list** is kept on this computer in `.bloodyharness/app/known/<machine's ID>.json`, readable only by you.

| In it | Not in it |
|---|---|
| Names, folders and IDs of projects | Any message, draft or summary |
| Title, time, pinned, and project of the 500 newest threads | Accounts, keys, models, settings |

- It is the app's memory of what it showed. No server ever reads it, and it is never sent anywhere.
- Titles can say something about the work, so **Remember the lists of other machines** in Settings turns it off and deletes the files. It is on by default.
- The file goes when the machine is removed or gets another address, because that may be another machine. A damaged file only means an empty list.

## Who answers on a new machine

**Decided by the user on 2026-12-26: keys are not copied.** No key ever leaves the server that keeps it, and nothing in the app offers to copy one. Each machine works with the harnesses that are installed and logged in there, by hand. So a remote machine is ready when its owner has made it ready, and [the rule that keys never come out](../architecture/client-server.md#rules-to-follow-from-the-start) stays without an exception.

The New thread page of a machine without provider accounts shows what is there:

```
  On build-box

  ┌──────────────────────────┐  ┌──────────────────────────┐
  │ Claude Code              │  │ OpenCode                 │
  │ Found on build-box       │  │ Found on build-box       │
  └──────────────────────────┘  └──────────────────────────┘

  No accounts on build-box yet. Add one…
```

- Choosing a harness is choosing who answers, as in the model menu.
- **Add one…** opens the accounts of that machine. A key typed there is stored there.
- If no harness is found either, the page says so, and that one has to be installed and logged in on that machine.

## Keeping our server up to date

The user allows the app to copy and update our own program without a question. So a machine whose server is too old for this app is updated by itself.

- **Only when nothing runs there.** The app asks the old server for its status first. While something runs, it waits and looks again, and the list says "Updates after its work", with **Update now** (the Machines page has room for "Will be updated when its work is done"). Then the server is asked to stop `WhenQuiet`, so a reply that begins just then still ends well.
- **It says so:** "Updating the server on build-box…" in the list, and afterwards one line that can be closed, with the version.
- **A server that has our number or a later one is never ended** by an update, even if the file on its disk is older, for example because another computer was faster. The app looks at the greeting before it sends `shutdown`, not after.
- **Each build has a number,** such as `0.1.0 (build 412)`. It is how many commits have changed what goes into the server, so it stays the same when only the app has changed, and nothing is updated for nothing. `scripts/server-build.sh` counts them, and puts the number into a copy of the source while building. The app knows the number of the servers that it has from `programs.json`, and a server says its own in the greeting. One that says none is older. Machines, Updates and Reports show it.
- **An older build that works with the app stays in use** until nothing runs there, and the list on the left says nothing about it. An open terminal counts as work there, also at its prompt. If an update fails, the old one goes on.
- **A development build has no number** and updates nothing by itself: one with changes that aren't committed.
- **Only to a newer version, never back.** The program is checked before it replaces the old one, as [today](phase-2.md). If it fails, the old one stays, the list says why, and the app doesn't try again by itself with the same version.
- **Only our own program in `~/.bloodyharness/bin`,** and only where the login works without asking. The first installation on a machine always asks. A server reached by a command of your own is never replaced.
- **Setting for each machine:** "Update the server there": **By itself** (default) or **Ask first**. This computer has it too.
- **If two computers use one machine,** the app on the other connects to the new server by itself: the old one says that it ends for another version, not for good. Servers up to build 339 don't say that yet, so when one of those is replaced, the other app stays disconnected until someone uses that machine in it. That app may be too old afterwards. It then says that the server is newer and that this app needs an update.

**This computer's own server follows the same rules.** An app that was updated may find the older server still running, because threads and terminals outlive the app. Nothing has to be sent, so the app only asks it to end once nothing runs in it, and starts its own.

- The number to compare with comes from the server program beside the app, which says it with `--version`. It isn't always the one in `programs.json`.
- **While something runs,** an older server that works stays in use, and the list says nothing. **Machines** shows "Update now…".
- **One of an older protocol** can't be used, so below the list it says "Updates after its work" and **What to do…**. The question whether to stop it only comes by itself if the update fails, or in a development build.
- **Two apps on one computer:** the one with the newer server replaces it. The other waits three seconds before it would start its own, so the older one doesn't come back in between.

Updating a harness is something else: it changes a program of the user's, so it needs their yes each time. That is a separate task.

## Settings

- **Machines** is a new page: every machine with its state, its projects, **Change**, **Test**, **Disconnect**, **Update**, **Remove**, "Connect when the app starts", "Update the server there" and "Remember the lists". It also adds a machine without a project.
- **Pages of this computer:** Appearance, Notifications, Machines.
- **Pages of one machine:** Accounts, Harnesses, Permissions, Prompts, Terminals and the rest. They have a line at the top, "For: build-box ▾", if there is more than one. They open for the machine of the open thread.

## Data

- **No stored format of a server changes.** Projects, threads and settings stay as they are, so older apps still work with them.
- `servers.json` gets nothing new. "Connect when the app starts" and "Update the server there" go into the app's own settings, as optional fields.
- New is only the folder `known/`.
- No new command, and the version of the protocol stays.

## Memory and speed

To be measured with five machines and 2,000 threads each, before the first step is released. The numbers are goals, nothing was measured yet:

| | Goal |
|---|---|
| From starting the app to the full list, while all remote machines are dead | Not more than 50 ms over today |
| Making the rows after a change | Under 5 ms |
| A frame while a reply streams on a machine that isn't shown | No new layout of the list, except when a thread's state changes |
| Choosing a thread on another machine | As fast as another thread on the same one |
| Memory of the app, compared with one machine and 2,000 threads | Under 30 MB more |
| Processor while nothing happens, five connections | Under 1 % of a core. Not measured with the whole app. The 50 wake-ups a second for each remote connection were real, and are gone |

- The rows are made from the threads in memory only when one of the lists has changed, and only visible rows are drawn, as today. The number that says "changed" must cover all machines.
- Each machine keeps its open thread in memory, but only the shown one keeps its pictures and its layout.
- Lists come whole at each connection, about 0.5 MB for 2,000 threads. That is fine on a LAN. Asking only for changes would need the server and is left out.

## How it is built

- **The list moves to `app.servers`**, because only that knows all machines. `app.side_rows` still makes the groups of one machine. A new part merges them into rows of (machine, row), and `app.draw_with` gets the list as a part to draw, as it gets the panels over the window now.
- **Each row's messages are wrapped in `At { server_id }`**, which exists and already leads to one machine. So IDs of two machines can't be mixed up. Keys of rows start with the machine's ID.
- **What belongs to the window and not to a machine** moves out of `app.State`: filter, scrolling, "archive shown", and what the sidebar shows.
- **Requests about a machine name it.** Connect, Try now, Change, Install and Log in mean "the one that is shown" today. That is the deepest change in the files of the SSH work.
- The known lists are written by `client`, which owns that folder.

## Steps

Each can be released.

1. **One list.** All machines connect at the start, projects and threads of all in one list, choosing a thread shows its machine. "Add a project" asks which known machine. Filter, unread, next thread, and threads and projects in ⌘K cover all. Page "Machines" in place of the menu, with today's form.
2. **Another machine while adding a project:** the one dialog from the address to the folder, and the New thread page with the harnesses found there.
3. **Our server is kept up to date** by itself.
4. **Machines that aren't there:** the last known lists, what needs you in the list, opening a thread connects.
5. **The rest of the table:** words in messages, archive, reports, "For: … ▾" in Settings.

Steps 1 and 2 are what the user asked for, so they stay small and come soon after each other. Step 1 begins with measuring the wake-ups of remote connections. If there are 50 a second for each, removing them belongs to it. Until step 4, a machine that can't be reached at the start has one row of its own in the list.

## Tests

- Several servers in memory, as the screens have now: two with the same thread and project IDs, one that never answers, one with a wrong clock, one that wants a password, one that is removed or moved while it is shown.
- Nothing typed, chosen, copied or deleted for one machine reaches another. That includes several selected threads.
- The start with five dead machines, with real time limits, through `Fleet`.
- Nothing in the app reads a key from one machine or sends one to another.
- An update by itself: only when nothing runs, never to an older version, never with a question, never for a command, once for each version, and not with "Ask first".
- The known list holds only what the table says. It is gone after removing the machine or changing its address.
- By hand: a real LAN machine from "Add a project…" to the first reply, without opening another page.

## Left out

- Copying keys, by the user's decision above.
- Moving or copying a project or thread between machines.
- Suggestions from your SSH config. Good for the address field later.
- Marking what happened while the app was closed as unread. The known list would make that possible.

## Decided

| Question | Answer |
|---|---|
| Copying keys to another machine | No, by the user |
| Titles of other machines' threads on this computer | Yes, with the switch, in a file only you can read. The user was told and hasn't answered |
| Connecting to every machine at the start | Yes, with a switch for each, and never asking anything unattended |
| New thread without a project | On this computer. Inside a project, on its machine |
| Updating our own server on other machines | By itself, by the user |
