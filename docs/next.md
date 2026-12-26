# Where we stopped

Work goes on since the evening of 2026-12-25. This page holds the open problems.

## Next, in this order

1. **[Compacting](phases/compacting.md)** is built. What is left: trying it with a real model and a real Ollama.
2. **[Small features](phases/small-features.md)** the user missed when testing. Group 1 is released. Pinning, archiving, finding, drafts, export and the macOS app and your own instructions are released.
3. **[Remote servers](phases/phase-2.md)** are built. They need tests with real machines, and [some parts were left out](phases/phase-2.md#left-out-for-now). [One list for all machines](phases/one-list.md) is built, except for words in some messages and "For: …" in Settings.
4. **[A sandbox for commands](phases/later.md#a-sandbox-for-commands):** an experiment on macOS.
5. **[Other coding harnesses](phases/harnesses.md)**, once the features now being built are released.
6. **[Images and files in messages](phases/attachments.md):** text files and pictures are built. PDF is next. No picture was sent to a real provider yet, so someone with keys should send one small one to each.
7. **[Files and terminal](phases/files-and-terminal.md):** seeing files can be built beside the harnesses. The server can run terminals. The app's side comes next.
8. **A question that waits across a restart** is asked again. Today the reply ends as stopped. It needs changes in how the store loads unfinished replies, in the shutdown and in the thread list.

## Open problems

- **After a crash of the server during a command**, the next start now ends all of it on a Mac, also what is just being started. Two gaps remain. On Linux, a process that starts another one while it is being ended can leave that one running. And if the command's shell is already gone, the rest isn't recognised, only named in the call's result.
- **A test is slow:** "whatever the text size, a long command can be allowed only once its last line was on screen" once took longer than its 30 seconds on a busy computer.
- **Notifications** were refused by macOS for a test app with an ad hoc signature, without asking the user. They may need a real signature.
- **A crash loses the usage record** of the request that was under way.
- **A data folder with a long path** (seen with a socket path of 110 characters) leaves the server running without its socket, and it says nothing. The app only reports that no server answers. macOS allows about 103 characters. The server should end with a clear message, or keep its socket somewhere shorter.
- **HTTPS** brings the server to 18 to 19 MB of memory, close to the limit of 20 MB.

- **Files can't be dropped on the window.** Blood 0.0.22 has no event for that in `ui`. We ask Blood for it, and until then files are pasted, chosen or named by their path. Choosing files and copied files don't exist in `ui.desktop` on Linux either.

## Never tried

Real provider accounts, Linux, SSH over a real network, and tools used by hand in the real window.

## Good to know

- For Claude Opus 4.6 to 4.8 and Sonnet 4.6, asking to see the thinking also turns it on, which costs more tokens.
- Prices come from models.dev as one file, so the site doesn't learn which providers you use. Where a price isn't certain, there is none.
- The parked branches can be deleted once their work is done or given up.
