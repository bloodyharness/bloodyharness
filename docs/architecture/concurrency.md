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
- **Stop takes effect at once.** The reply is saved and its thread is free, even if the provider takes seconds to let go. Late text is ignored.
- One task looks after all connections and timers, and sleeps when there is nothing to do. Each command runs in its own task.
- Each [terminal](../phases/files-and-terminal.md#plan-for-the-terminal) has a task of its own, which alone reads the program and keeps the screen. Others leave their wishes in its inbox and never wait for it. Looking at a terminal and typing into it need no other task.

**Known limits:** one lock covers starting and ending replies, opening threads and changing accounts, so a very slow disk delays those for everyone, though not streaming. A thread over 16 MB can't be opened, because that is the largest message. Only a file changed by hand can get that large.

In the app, the thread list shows which threads are working, finished but unread, or failed.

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
- After a restart, mark unfinished replies as stopped, with their saved text. The user can retry.

If this proves a problem in practice, moving risky work such as tools into separate processes is the next step.
