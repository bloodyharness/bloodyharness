# Where we stopped

Work goes on since the evening of 2026-12-25. This page holds the open problems.

## Next, in this order

As of 2026-12-27, in the late afternoon. Joined for the next release: "Add to this reply" with OpenCode and Codex and a question before they and ACP harnesses run what a project names ([harnesses](phases/harnesses.md)), a Stop that counts only when the harness has stopped, the repairs from two more looks at the [sandbox](phases/sandbox.md), a start that no longer waits for the login shell, repairs for [Linux](phases/linux.md), and the first improvements from a [first look at the app](phases/first-look.md).

1. **One rule for what a project brings,** Claude Code too, with a setting for each machine: ask, use without asking, or leave out. Being built.
2. **[MCP](phases/mcp.md)** for our own models, step 1: tools with text and pictures. Built. A second look found holes that are repaired first. Questions from a server and signing in with a browser follow.
3. **The order of Settings** ([first look](phases/first-look.md)): four pages, everything counts at once, "Limits…", the same switches, and adding files on Linux.
4. **A sandbox for commands on Linux:** [planned](phases/linux.md#a-sandbox-for-commands-a-plan), begins with a trial on a real Ubuntu.
5. **A smaller server:** with MCP it has 9.65 of 10 MB.
6. **One OpenCode program for each machine**, as a setting that is off at first, if measuring shows that it saves enough.
7. **To be tried with the real thing:** a PDF with each provider, [a question that waits across a restart](phases/waiting-questions.md) in each harness, a real Docker or Podman, [compacting](phases/compacting.md) with a real model and a real Ollama, and [remote servers](phases/phase-2.md) with a real second machine.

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
