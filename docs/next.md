# Where we stopped

Work goes on since the evening of 2026-12-25. This page holds the open problems.

## Next, in this order

1. **Fix what the independent review found**, being built. Nothing in mode Ask gets past the questions. The weak spots are links and git folders in the mode that allows edits, a project folder that is moved or replaced, and buttons that allow more than they say. Until this is done, use tools only on a copy of a project.
2. **The app's side** of selecting text, editing, numbers, the queue, appearance, effort and reports, being built. The server's side is done.
3. **[Small features](phases/small-features.md)** the user missed when testing. Group 1 is being built, the rest is proposed.
4. **[Remote servers](phases/phase-2.md):** connecting and installing first, then the screens.
5. **[A sandbox for commands](phases/later.md#a-sandbox-for-commands):** an experiment on macOS.
6. **A question that waits across a restart** is asked again. Today the reply ends as stopped. It needs changes in how the store loads unfinished replies, in the shutdown and in the thread list.

## Open problems

- **A crash loses the usage record** of the request that was under way.
- **Memory on macOS** can show up to 250 MB for a while after tool output of 10 MB, although the server holds about 2 MB. `MallocLargeCache=0` avoids it, but commands would inherit it. A failed attempt is on `park/server-memory`.
- **HTTPS** brings the server to 18 to 19 MB of memory, close to the limit of 20 MB.
- **The server's program** is 4.8 MB, close to the limit of 5 MB. Built with `--opt s` it is 3.95 MB and passes all tests. Whether it is slower wasn't measured on a quiet machine.

## Never tried

Real provider accounts, Linux, SSH over a real network, and tools used by hand in the real window.

## Good to know

- For Claude Opus 4.6 to 4.8 and Sonnet 4.6, asking to see the thinking also turns it on, which costs more tokens.
- Prices come from models.dev as one file, so the site doesn't learn which providers you use. Where a price isn't certain, there is none.
- The parked branches can be deleted once their work is done or given up.
