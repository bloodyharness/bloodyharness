# Where we stopped

Work goes on since the evening of 2026-12-25. This page holds the open problems.

## Next, in this order

As of 2026-12-26, in the evening. Released today: one list for all machines, Codex, OpenCode through its own server and going back in it, the Updates page, previews of Markdown and PDF, passwords in the keychain, icons that need no font, and the [Changes tab](phases/changes.md).

1. **The app on Linux:** "Open folder", "keyring", and text that isn't cut off when it is large. Being tested.
2. **[Other coding harnesses](phases/harnesses.md):** MCP tools, subagents and web search of Codex and Claude Code are being tested. Then undo with files for OpenCode, and "Add to this reply" for a message in the queue.
3. **[Undo this file](phases/changes.md#undo-this-file)** in the Changes tab. Being built.
4. **A question that waits across a restart** is asked again. Today the reply ends as stopped. It needs changes in how the store loads unfinished replies, in the shutdown and in the thread list.
5. **Files by name in a message:** typing `@` offers the project's files, for our own models and for harnesses, on every machine.
6. **[Images and files in messages](phases/attachments.md):** text files and pictures are built. PDF and HEIC are next. No picture was sent to a real provider yet, so someone with keys should send one small one to each.
7. **[A sandbox for commands](phases/later.md#a-sandbox-for-commands):** an experiment on macOS.
8. **To be tried with the real thing:** [compacting](phases/compacting.md) with a real model and a real Ollama, and [remote servers](phases/phase-2.md) with a real second machine.

## Open problems

- **After a crash of the server during a command**, the next start now ends all of it on a Mac, also what is just being started. Two gaps remain. On Linux, a process that starts another one while it is being ended can leave that one running. And if the command's shell is already gone, the rest isn't recognised, only named in the call's result.
- **Notifications** were refused by macOS for a test app with an ad hoc signature, without asking the user. They may need a real signature.
- **A crash loses the usage record** of the request that was under way.
- **A data folder with a long path** (seen with a socket path of 110 characters) leaves the server running without its socket, and it says nothing. The app only reports that no server answers. macOS allows about 103 characters. The server should end with a clear message, or keep its socket somewhere shorter.
- **HTTPS** brings the server to 18 to 19 MB of memory, close to the limit of 20 MB.

- **Files can't be dropped on the window.** Blood 0.0.22 has no event for that in `ui`. We ask Blood for it, and until then files are pasted, chosen or named by their path. Choosing files and copied files don't exist in `ui.desktop` on Linux either.

## Never tried

Real provider accounts, a real second machine in the one list, the real keychain, updating a harness for real, PDFs on Linux, and Codex and OpenCode with the user's own login.

## Good to know

- For Claude Opus 4.6 to 4.8 and Sonnet 4.6, asking to see the thinking also turns it on, which costs more tokens.
- Prices come from models.dev as one file, so the site doesn't learn which providers you use. Where a price isn't certain, there is none.
- The parked branches can be deleted once their work is done or given up.
