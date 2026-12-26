# One list for all machines

Status: proposed, 2026-12-26. Nothing is built. It changes how [remote servers](phase-2.md) look, not how they are reached.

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
│ ⌄ pi-lights           ○ pi   │   not connected, grey
│     Needs your password      │
│     Log in…                  │
│     Blink on errors          │
│ ──────────────────────────── │
│ ▤  Archived threads          │
│ ▥  Reports                   │
│ ⚙  Settings                  │
└──────────────────────────────┘
```

- **A remote project shows its machine's name**, small, at the end of its row. Its place is always kept, so `⋯` on hover moves nothing.
- **Connected is what one expects**, so it has no sign. `○` is not connected, and a blue dot is connecting. A tip says it in words, and so does VoiceOver.
- **Projects stand in one order, the last used first**, wherever they are. The times come from each machine's own clock. One that lies in the future counts as now, so a wrong clock can't keep a project on top.
- **Two projects with the same name** on two machines stay two projects.
- **Chats** without a project are grouped by machine only if another machine has some. Pinned threads of all machines stand together.
- **A machine without projects and chats isn't in the list**, only in Settings. If it was never read, for example because it wants a password, it has one row of its own with what to do.
- **What needs you stands under the first project of a machine**, once: "Needs your password", "Can't connect", "The server is too old", each with its button. Nothing opens by itself.

The server menu, its shortcut and "Add a server…" go. The line about the connection at the bottom goes too: it returns only when this computer's own server has a problem.

### What covers which machines

| | Covers | How it says so |
|---|---|---|
| Filter, "Next thread" | All | |
| ⌘K: threads and projects | All | The machine's name behind each remote one |
| ⌘K: words in messages | All that are connected | "Not searched: pi, which isn't connected" |
| ⌘K: actions and models | The machine of the open thread | |
| Selecting several threads | All. Each machine gets its part | A failure names the machine |
| Archived threads | All, grouped by time | Names those that aren't connected |
| Unread marks | All, at the thread | |
| Notifications, number on the icon | All, as today | With "Show titles and text" on, the machine's name stands in the title |
| Reports | All added up, with a filter "Machine" | "Without pi, which isn't connected". Accounts of two machines are never one line, even with the same name |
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

## Accounts on a new machine

A new machine has no accounts. When its New thread page would show the welcome, it asks instead:

```
  Use your accounts on build-box too?

  ☑ OpenAI            with its key
  ☑ Anthropic work    with its key
  ☐ Ollama            would mean the Ollama on build-box
  ☐ Google Cloud      signs in with a command. It must exist there

  The keys are stored on build-box. Its administrators can read them.
  Later changes here don't go there by themselves.

  [Not now]   [Use them there]        Set up another account · Use a harness
```

- **Nothing is sent before the click**, Enter means "Not now", and the page never comes back after that. It stays at **Settings > Accounts > Copy from this computer…**.
- An account goes with its address, its own models and their settings. One that is there already is left alone.
- Only from this computer to another machine. Never between two others, and never back.
- Logins of harnesses stay with their machine. The page says how to log in there, in the terminal of the app.

**This needs a new decision.** Today keys go in and [never come out](../architecture/client-server.md#rules-to-follow-from-the-start), so the app can't copy one. Three ways:

| Way | For | Against |
|---|---|---|
| **A new command to this computer's server** hands the chosen keys to the app, which passes them on | One click. The key is in no file, argument, variable or log on the way | It breaks a clear rule. Whoever reaches our socket can then ask for keys. But whoever can do that has your rights and can read `secrets.json` anyway. The server refuses programs that a model runs, which is [a hurdle and not a boundary](harnesses.md#the-server) |
| **Copy all but the key**, and ask for each key once | The rule stays | You need each key again, which many keep nowhere else |
| **Requests go through this computer**, so keys never leave it | Safest for keys | Work there stops when the laptop sleeps, which is what remote machines are for |

Recommended: the first, and the second when the user says no to it or a server is too old.

## Settings

- **Machines** is a new page: every machine with its state, its projects, **Change**, **Test**, **Disconnect**, **Update**, **Remove**, "Connect when the app starts" and "Remember the lists". It also adds a machine without a project.
- **Pages of this computer:** Appearance, Notifications, Machines.
- **Pages of one machine:** Accounts, Harnesses, Permissions, Prompts, Terminals and the rest. They have a line at the top, "For: build-box ▾", if there is more than one. They open for the machine of the open thread.

## Data

- **No stored format of a server changes.** Projects, threads and settings stay as they are, so older apps still work with them.
- `servers.json` gets nothing new. "Connect when the app starts" and "Not now" go into the app's own settings, as optional fields.
- New is only the folder `known/`.
- The first way for accounts adds one command with its name in `Welcome.features`. The version of the protocol stays.

## Memory and speed

To be measured with five machines and 2,000 threads each, before the first step is released. The numbers are goals, nothing was measured yet:

| | Goal |
|---|---|
| From starting the app to the full list, while all remote machines are dead | Not more than 50 ms over today |
| Making the rows after a change | Under 5 ms |
| A frame while a reply streams on a machine that isn't shown | No new layout of the list, except when a thread's state changes |
| Choosing a thread on another machine | As fast as another thread on the same one |
| Memory of the app, compared with one machine and 2,000 threads | Under 30 MB more |
| Processor while nothing happens, five connections | Under 1 % of a core. Phase 2 noted 50 wake-ups a second for each remote connection, never measured |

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
2. **Another machine while adding a project:** the one dialog from the address to the folder.
3. **Machines that aren't there:** the last known lists, what needs you in the list, opening a thread connects.
4. **Accounts on a new machine.**
5. **The rest of the table:** words in messages, archive, reports, "For: … ▾" in Settings.

After steps 1 and 2 the user can work with local and remote projects side by side. Step 4 may come before 3 if entering keys again hurts more than an empty list at the start.

## Tests

- Several servers in memory, as the screens have now: two with the same thread and project IDs, one that never answers, one with a wrong clock, one that wants a password, one that is removed or moved while it is shown.
- Nothing typed, chosen, copied or deleted for one machine reaches another. That includes several selected threads.
- The start with five dead machines, with real time limits, through `Fleet`.
- No key in a file, argument, variable, log or error, and none sent before the click or after "Not now".
- The known list holds only what the table says. It is gone after removing the machine or changing its address.
- By hand: a real LAN machine from "Add a project…" to the first reply, without opening another page.

## Left out

- Moving or copying a project or thread between machines.
- Suggestions from your SSH config. Good for the address field later.
- Marking what happened while the app was closed as unread. The known list would make that possible.

## Questions

1. **May this computer's server hand keys to the app**, after a clear yes? Recommended: yes. It changes a rule, so it needs the user's own answer.
2. **May the titles of other machines' threads be kept on this computer?** Recommended: yes, with the switch.
3. **Connect to every machine at the start?** Recommended: yes. It starts our server there.
4. **Does New thread without a project always mean this computer?** Recommended: yes. The other way is the machine of the open thread, which is easy to overlook.
