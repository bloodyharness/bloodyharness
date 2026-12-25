# Where we stopped

Work goes on since the evening of 2026-12-25. This page holds the open problems.

## Next, in this order

1. **Effort and price for each model in Settings, and the reports page**, being built. The rest of the app's side is released.
2. **[Small features](phases/small-features.md)** the user missed when testing. Group 1 is released. Pinning, archiving, search, export, instructions and drafts are being built.
3. **[Remote servers](phases/phase-2.md):** connecting and installing first, then the screens.
4. **[A sandbox for commands](phases/later.md#a-sandbox-for-commands):** an experiment on macOS.
5. **A question that waits across a restart** is asked again. Today the reply ends as stopped. It needs changes in how the store loads unfinished replies, in the shutdown and in the thread list.

## Open problems

- **A crash loses the usage record** of the request that was under way.
- **Syncing models waits for the price list**, a download of 7.5 MB, for up to 60 seconds. The models should be answered first.
- **HTTPS** brings the server to 18 to 19 MB of memory, close to the limit of 20 MB.
- **The server's program** is 4.8 MB, close to the limit of 5 MB. Built with `--opt s` it is 3.95 MB and passes all tests. Whether it is slower wasn't measured on a quiet machine.

## Never tried

Real provider accounts, Linux, SSH over a real network, and tools used by hand in the real window.

## Good to know

- For Claude Opus 4.6 to 4.8 and Sonnet 4.6, asking to see the thinking also turns it on, which costs more tokens.
- Prices come from models.dev as one file, so the site doesn't learn which providers you use. Where a price isn't certain, there is none.
- The parked branches can be deleted once their work is done or given up.
