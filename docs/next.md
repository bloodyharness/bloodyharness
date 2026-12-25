# Where we stopped

Work goes on since the evening of 2026-12-25. This page holds the open problems.

## Next, in this order

1. **Find out why a server sometimes dies while starting in the end-to-end tests.** See below.
2. **Fix what the independent review found.** 14 findings, none high: nothing in mode Ask gets past the questions. The weak spots are links and git folders in the mode that allows edits, a project folder that is moved or replaced, and buttons that allow more than they say. Until this is done, use tools only on a copy of a project.
3. **The server's side of versions, the queue, a thread's own view, and usage** ([parts 3, 4 and 7](phases/app-feedback.md)). The app hides what the server doesn't list in `Welcome.features` (`packages/protocol/features.blood`; `core.blood` builds `Welcome` in two places).
4. **Prices in the server.** The branch `park/prices-in-server` has it for the model sync, made before the tool loop was merged. Also left: `providers.known_model` for Azure and Google Cloud, which have no model list, and `Store.add_usage` with `protocol.request_cost` after each request. `GetUsage` is answered from `Store.usage`.
5. **The app:** selecting text and right-click menus, editing a message, numbers of a reply, the queue, effort for each model, reports, and appearance. For selecting text, `Run` and `TextLine` first need to know their place in the message. New sizes belong in `Look`.
6. **After that:** [remote servers](phases/phase-2.md).

## Open problems

- **A server sometimes dies while starting, in the end-to-end tests.** Nothing is printed and `.bloodyharness` isn't created. One case was captured. A handful of other failures, in the full checks of four agents on a busy machine, may have the same cause. It is not known whether it can happen outside of tests. The app would start another server.
  - Seen again at a load of only 5, right after the program was built.
  - Ruled out: a slow first start of a new program (0.6 s), tests sharing a folder, a test's clean-up ending other servers, and starting it outside of the tests: 264 starts during a full check, 168 of programs never seen before, six at once, and 180 of a known one.
  - Next step: print how the dead server ended, by signal or with a status, and look at what runs at the same moment. A failed test now prints its error, the server's output and the process list.
- **A command can outlive the server** if the server is killed between starting it and noting it down. `tools` has to hold the command back until `started` has returned.
- **Memory on macOS** can show up to 250 MB for a while after tool output of 10 MB, although the server holds about 2 MB. `MallocLargeCache=0` avoids it, but commands would inherit it. A failed attempt is on `park/server-memory`.
- **HTTPS** brings the server to 18 to 19 MB of memory, close to the limit of 20 MB.
- **The server's program** is 4.6 MB, close to the limit of 5 MB.

## Never tried

Real provider accounts, Linux, SSH over a real network, and tools used by hand in the real window.

## Good to know

- For Claude Opus 4.6 to 4.8 and Sonnet 4.6, asking to see the thinking also turns it on, which costs more tokens.
- Prices come from models.dev as one file, so the site doesn't learn which providers you use. Where a price isn't certain, there is none.
- The parked branches can be deleted once their work is done or given up.
