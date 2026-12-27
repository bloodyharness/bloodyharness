# Where we stopped

Work goes on since the evening of 2026-12-25. This page holds the open problems.

## Next, in this order

As of 2026-12-27, at noon. Joined for the next release: [files by name in messages](phases/names-in-messages.md), Codex's versions, plan limits, typed answers and compacting, pictures and files for [harnesses](phases/harnesses.md), a [sandbox for commands](phases/sandbox.md) on macOS (off at first), repaired [containers](phases/containers.md) with "Start…", requests that a crash cut off in Reports, and [one reader for JSON](architecture/json.md) that makes the server 1.1 MB smaller.

1. **"Add to this reply"** for a message in the queue, with OpenCode and Codex. Being tested.
2. **[Codex](phases/harnesses.md):** saying so when its own terminal went back or on in a conversation, and plain words for a version that is too old. Being tested.
3. **A chosen data folder that is missing** is never made anew at a start, and on Linux "Keep running after logout". Being tested.
4. **[MCP](phases/mcp.md)** for our own models: designed and tried, waits for a yes to the plan.
5. **To be tried with the real thing:** a PDF with each provider, [a question that waits across a restart](phases/waiting-questions.md) in each harness, a real Docker or Podman, [compacting](phases/compacting.md) with a real model and a real Ollama, and [remote servers](phases/phase-2.md) with a real second machine.

## Open problems

- **After a crash of the server during a command**, the next start now ends all of it on a Mac, also what is just being started. Two gaps remain. On Linux, a process that starts another one while it is being ended can leave that one running. And if the command's shell is already gone, the rest isn't recognised, only named in the call's result.
- **Notifications** were refused by macOS for a test app with an ad hoc signature, without asking the user. They may need a real signature.
- **HTTPS** brings the server to 18 to 19 MB of memory, close to the limit of 20 MB.

- **Files can't be dropped on the window.** Blood 0.0.22 has no event for that in `ui`. We ask Blood for it, and until then files are pasted, chosen or named by their path. Choosing files and copied files don't exist in `ui.desktop` on Linux either.

## Later

- **A way to search Settings** ([first look](phases/first-look.md), item 15). The pages are many and a setting seen once is hard to find again. A search field that finds the lines of all pages, and the palette (Ctrl+K) could offer them too. Not in the first look's hashes.

## Never tried

Real provider accounts, a real second machine in the one list, the real keychain, updating a harness for real, PDFs on Linux, a PDF or a picture with a real provider, and Codex and OpenCode with the user's own login.

## Good to know

- For Claude Opus 4.6 to 4.8 and Sonnet 4.6, asking to see the thinking also turns it on, which costs more tokens.
- Prices come from models.dev as one file, so the site doesn't learn which providers you use. Where a price isn't certain, there is none.
- The parked branches can be deleted once their work is done or given up.
