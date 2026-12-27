# Concurrency

Status: built in `packages/server`. Tested on macOS with ten replies at once from a local test provider, and up to 64 with stand-ins.

## Goal

Several threads can work at once. Switching threads, or closing the window, never pauses or cancels a reply.

## How

- Every active reply runs in its own forked task on the server.
- **One reply at a time per thread**, any number of threads at once. Sending to a busy thread is refused, and the app shows Stop instead of Send.
- Only Stop, deleting the thread or shutting down the server cancels a reply. Switching threads sends the server nothing that affects work.
- One failed reply doesn't affect the others.
- Limit active replies to 64, as a safety cap. Over that, the server gives a clear error.
- **Stop takes effect at once.** Clients hear so before anything is saved. Its thread is free after the save, even if the provider takes seconds to let go. Late text is ignored.
- **A reply of a harness counts as stopped only when the harness has confirmed it,** or when its program has been ended with all that it started. Until then it could change files. The app shows "Stopping…" meanwhile, and "Send" during a reply waits in the same way. That usually takes 20 to 200 ms, and at most 3 seconds with ACP and Codex and 5 with OpenCode, plus the end of the program. A second Stop ends the program at once. What the harness says about an added message counts until then. No command and no window waits for it. Stop answers at once, and the end comes as an event. What needs the ended reply (a new message, an edit, a new version, compacting, going back, deleting) is noted (`State.later`) and begins when the harness's turn is over, in the order in which it came. Whatever follows it in the same thread comes after it. Other threads and a second Stop go on. A message that is sent during a Stop waits in the thread's queue meanwhile, so it is on the disk. The rest is only in memory. If the server ends then, the app still has it and gives it back.
- One task looks after all connections and timers, and sleeps when there is nothing to do. Each command runs in its own task.
- Each [terminal](../phases/files-and-terminal.md#plan-for-the-terminal) has a task of its own, which alone reads the program and keeps the screen. Others leave their wishes in its inbox and never wait for it. Looking at a terminal and typing into it need no other task.

**Known limits:** changes to one thread wait for each other's saves. A thread over 16 MB can't be opened, because that is the largest message. Only a file changed by hand can get that large.

In the app, the thread list shows which threads are working, finished but unread, or failed.

## Locks

Taken in this order, and never the other way round:

1. **A thread's own lock** (`Core.hold`). Nobody holds two, except `save_copy` in a fork: it also takes that of the new thread. Only the clean-up of files can want that one too, and it holds no other, so nobody can wait in a circle.
2. **`accounts`**: accounts with their keys and model lists, and harness entries with what they say about themselves.
3. **`projects`**: projects, settings, saved prompts and the drafts of threads that don't exist yet.
4. **`Active.saving`**: one save of a reply at a time. **`noting_terminals`**: the same for the list of terminals. **`questions`**: whoever changes `waits` in a call's record, so that it can't come back once the call has begun. Nobody holds two of these.
5. **`state`**: everything in memory. Never held during any disk, network or tool work. Reading the store's list of threads is allowed, because that is in memory too.
6. The store's own locks, for each file. The inbox of a terminal is also taken while `state` is held, and never the other way round.

Nobody waits for a provider, a tool, a harness or the user while holding 1 to 5.

### What each part needs

Until December 2026 one lock, `editing`, covered all of this. It is gone, and these were its users:

| Where | What it protects | Lock now |
|---|---|---|
| `start_reply`, `queue_or_start`, `stop_and_start` | one reply per thread; nothing changes the file between reading it and the reply's start | thread |
| the same, and `begin_idle`: the check against the limits and a quiet stop | that no more start than fit, and that no start is overlooked | none: a place is taken in `state` (see below) |
| `usable_account` | the key belongs to the address beside it | accounts. A start reads the account or harness entry only after it has its place in `state`, so a deletion or "turned off" is either seen by the start or sees the start |
| `finish_reply`, `end_reply`, `start_next` | one end for each reply; nobody sees a thread between a reply and the next one from its queue | thread |
| `stop_reply`, `stop_held` | the same | none to take effect: see "Stop". Then thread, to save |
| `add_late_thinking`, `tell_left`, `undo_edit` (its note in the thread) | reading, changing and saving a thread belong together | thread |
| `change_thread`: rename, model, pin, archive, permissions, instructions, rating, view, title | the same | thread |
| `edit_queued`, `remove_queued`, `move_queued` | the same, and each message in one place | thread |
| `select_branch`, `delete_thread` | the same. Deleting a thread that works stops it first, like Stop | thread |
| `fork_thread` | the first thread and its files stay until they are copied | the first thread's |
| `save_copy` in it | the files of the copy are there before the copy is, and mustn't look like those of a thread that is gone | also the new thread's, until it is saved |
| `export_thread`, `get_tool_detail`, `write_title` | one state of the thread. The export has a hash, so pieces of two states never mix | as `current_thread` |
| `open_thread`, `current_thread` | an answer holds every event up to its number | thread, and none while a reply is active: then all is in `state` |
| `begin_idle`, the end of `compact_idle` | no reply starts while a thread is compacted | thread |
| `create_thread` | its project isn't forgotten between check and save | projects. An account or harness entry that goes meanwhile is found by the start of its first reply |
| `list_threads` | nothing: the store knows of a save before its event is sent | none |
| `judge`, `ask`, `take_question` | no answer or change of permissions comes between deciding and waiting | thread for all of it. The question is saved without `projects`. Then, holding it, the permissions are read again: if they changed, it is decided again, otherwise the question is shown |
| `begin_wait`, `end_wait`, `note_starts`: whether a call has asked and not begun | a command never runs while its record says that nothing has begun | questions, for reading, changing and saving the record |
| `take_up`, a job at the start: [questions of the last server](../phases/waiting-questions.md) | nobody sees such a thread before its reply goes on | thread, already held when the server begins. Then accounts and questions |
| `answer_tool`, `answer_harness` | the first answer counts | thread. "Allow in this project" also takes projects |
| `answer_tool` letting other threads of the project go on | that each goes on once | `state`: whoever finds the question still open. So a thread's own answer has to look again as well |
| `save_drafts` of threads | reading, changing and saving a thread | each thread's, one after another |
| `set_new_draft`, `save_drafts` of new threads | the project exists; the newest text wins | projects |
| `save_account`, `duplicate_account`, `delete_account`, `set_key` | unique names; a key never stays beside a new address | accounts |
| `test_account`, `sync_models`, `update_prices`, `store_harness`, `check_harness` | the result still fits the entry | accounts |
| `delete_harness` | no reply goes on with a harness that is gone | accounts for the entry. Then the lock of each thread that has or is about to have a reply in `state`, one after another |
| programs of harnesses: `note_program`, `look_after_programs`, `close_program` | they never took `editing` | none. `state` says which note belongs to which thread, and each note is one file. What a program says after its thread was deleted finds no reply and no file, and a list entry comes only from what the store knows at that moment |
| `open_project`, `edit_project`, `keep_project_files` (what the user let a harness load), `forget_project`, `save_prompt`, `delete_prompt`, `save_settings` | unique names; reading, changing and saving belong together | projects |
| `open_terminal` | its project isn't removed between the look at it and the terminal's place on the list | projects. So removing a project finds the terminal and refuses, or the terminal finds no project |
| closing the terminals of a project that is removed | that none is left in a project that is gone | projects, and one step in `state` that refuses if a program runs, and otherwise closes them all |
| `end_left_terminals`, a job at the start | it waits for programs that a killed server left, so it holds nothing while it does | none. Each terminal's note changes in one step in `state`, and `noting_terminals` keeps the saves in order |
| `families`: what runs for a model, whose programs may not use the server | a new connection sees the whole list or none of it | `state`, in one step each |
| the terminals themselves | what they show and who looks at them | none of these: only a terminal's own task touches it |
| what the user sees of files (`show_files`, `find_names`, watching) | nothing: it is only read | none |
| `launch`, `push_queued`: files of a message | a file is the thread's own before anything that names it is saved | thread |
| `set_draft` with other files than before | the same, until the draft in memory names them. With the same files, or none, everything happens in one step in `state` | thread |
| `set_new_draft` with files | what it names is still among the new files | projects |
| `clean_files` | nothing goes that a thread names, or is about to name | each thread's, one after another. A thread that is gone is looked at again while holding it. For new files projects, as for the drafts that name them. The disk is searched before, without a lock |
| a file that a draft has just let go | the message with it may still be on its way | none: `State.spared` keeps it for one clean-up, and its thread goes on knowing it |
| sending the pieces of a file | nobody else knows its ID | none |
| `take_text`: saving what the user wrote into a file | each text in pieces has one owner; nobody changes the file between comparing and replacing | `state`, in one step each, for the pieces under way. Then the file tools' own lock of that file, which the model's tools take too. None of the others is held meanwhile |
| `arrange`: new files, names, places, copies and deleting | nobody changes the file while it moves; nothing is ever replaced | the file tools' own lock of the old path, which the model's tools take too. The new name needs none: the system refuses a name that is taken, in one step |
| `restore_file` | nothing saves the file meanwhile | the store's lock of that file |
| `stop_when_quiet` | that a reply which is just starting isn't overlooked | none: its place in `state` counts |
| `end_all` | every reply and draft is saved | `stopping` is set in `state` first, so nothing new starts. Then each thread's, until none has or starts a reply. The server's limit of 5 s is for all of them together. Terminals are told to end in the step that sets `stopping`, and each does so in its own task, so they need about 1 s side by side with the saves |

**What it brought**, measured on 27 December 2026 on an 8-core Mac with little else running. Ten replies start together, over ten connections, in ten threads of about 500 KB each. In milliseconds until a reply has started, the middle of 8 rounds and in brackets the best and worst:

| | One lock | A lock for each thread |
|---|---|---|
| Last of the ten, calm | 96 (77 to 320) | 52 (44 to 62) |
| Last of the ten, all cores and the disk busy | 119 (83 to 342) | 69 (43 to 184) |
| First of the ten, calm | 14 (11 to 58) | 31 (17 to 39) |
| First of the ten, busy | 11 (8 to 84) | 36 (8 to 124) |

So the last one waits about half as long. The first one waits longer, because the others now work beside it. For the busy rounds, 16 loops kept the cores busy and 20 writers the disk. They are few rounds, so only the large difference counts.

**Stop** marks the reply in `state` at once: its request or tool is cancelled, nothing more is added, and clients hear `ReplyStopping`. Only then it waits for the thread's lock, ends the reply and saves it. The command is answered after that save, as before. If it ended nothing, also because the reply was just ending by itself, it ends the thread's harness program, which may go on after its reply.

**The life of a thread's lock.** It is made in `state` when the first task asks for it, and counts who holds it or waits for it. The last one to let go removes it, also in `state`. It doesn't depend on whether the thread exists. So two tasks never hold different locks for one thread, also not when a late command follows its deletion.

**A place for a reply.** Between the check and the moment a reply is active lies a save. So the check notes the thread in `State.starting`, in one step with the check. It counts as active for the limits, for a quiet stop and for the end of the server, until the reply is active or couldn't start.

**The end of the server.** It may exit once every reply is saved, although some tasks still wait for a provider. A task whose last save matters has to be counted in `state` before that save, in the same step that says that its work is over, and until after it: `tools_at_work`, `ends_to_note` for the ends of terminals, and `draft_saves` for drafts. The loop looks at these counts before it exits. Only a disk that doesn't answer within `STOP_NS` still loses something.

**For whoever merges a branch from before this** (such as `wave12/claude-code`), where `core.editing` no longer compiles:

1. About one thread: `core.hold(id)` and `defer core.let_go(id)`. Under it, read with `core.held_thread(id)`, never `current_thread`, which would wait for itself.
2. About accounts, keys, models or harness entries: `core.accounts`. About projects, settings, prompts or new drafts: `core.projects`, or `core.with_projects`. Take them in the order above.
3. Before a reply starts: `core.take_place(id)`, only then read the entry, and `core.give_place_back(id)` if it fails.
4. To stop something: `core.stop_and_hold(id)`, then `core.stop_held(id)`. When it answers `.None`, a harness has to confirm first: note what comes next with `State.put_off`, and wait for nothing.
5. Never call a provider, a harness or a tool, or wait for the user, while holding any of them. Add a line to the table.

## Use `fork`, not `par_map`

Tested on an 8-core Mac with 40 replies of 2 seconds each from a local test server:

| Approach | Streaming at once | Total time |
|---|---|---|
| `std.tasks.par_map` | 8 (one per core) | 10.2 s |
| `scope` + `fork` | 40 | 2.1 s |

Each fork uses a system thread while waiting. Blood's source puts the limit at roughly 250 on this machine. If we ever need more, `http.ClientReactorCore` handles many connections on one thread.

`http.Tls` can't be shared between tasks, so each reply provides its own.

## Sending text to clients

- The server groups text for about 30 ms per reply before sending an event. Without this, many fast replies could overflow a client's queue.
- In the app, the connection task puts events in a channel. While anything is active, a timer of about 33 ms (`Shell.every`) drains it and redraws once.
- The app updates only the open thread's text. Other threads just update their status in the list.

## If the server crashes

A Blood trap, such as an out-of-range index or integer overflow, ends the whole process, so **one bug can stop every active reply**. To limit that:

- Treat all provider and client data as untrusted. Use lookups and arithmetic that return errors, not ones that trap.
- Save partial replies about once a second while streaming, and less often when saving is slow: the wait is at least ten times as long as the last save took.
- Stop a reply at 8 MiB and keep its text. Take no new message in a thread over 7 MiB.
- After a restart, mark unfinished replies as stopped, with their saved text. The user can retry. One that waited for the user [asks again](../phases/waiting-questions.md).

If this proves a problem in practice, moving risky work such as tools into separate processes is the next step.
