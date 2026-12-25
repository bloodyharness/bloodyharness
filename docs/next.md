# Where we stopped

Work goes on since the evening of 2026-12-25. This page holds the open problems.

## Next, in this order

1. **[Small features](phases/small-features.md)** the user missed when testing. Group 1 is released. Pinning, archiving and finding are built. Drafts, export, instructions, notifications and a real macOS app are being built.
2. **[Remote servers](phases/phase-2.md):** connecting and installing first, then the screens.
3. **[A sandbox for commands](phases/later.md#a-sandbox-for-commands):** an experiment on macOS.
4. **[Other coding harnesses](phases/harnesses.md)**, once the features now being built are released.
5. **[Files and terminal](phases/files-and-terminal.md):** seeing files can be built beside the harnesses. Blood has the main parts for the terminal, which need an experiment first.
6. **A question that waits across a restart** is asked again. Today the reply ends as stopped. It needs changes in how the store loads unfinished replies, in the shutdown and in the thread list.

## Open problems

- **Three servers at once sometimes hang** in an end-to-end test, about one run in six. The app doesn't use that code yet. Being looked at, before the screens for remote servers.
- **A test with an endless reply** fails now and then after 20 seconds. Being looked at as a possible stall in the server.
- **Notifications** were refused by macOS for a test app with an ad hoc signature, without asking the user. They may need a real signature.
- **A crash loses the usage record** of the request that was under way.
- **HTTPS** brings the server to 18 to 19 MB of memory, close to the limit of 20 MB.

## Never tried

Real provider accounts, Linux, SSH over a real network, and tools used by hand in the real window.

## Good to know

- For Claude Opus 4.6 to 4.8 and Sonnet 4.6, asking to see the thinking also turns it on, which costs more tokens.
- Prices come from models.dev as one file, so the site doesn't learn which providers you use. Where a price isn't certain, there is none.
- The parked branches can be deleted once their work is done or given up.
