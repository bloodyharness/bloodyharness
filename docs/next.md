# Where we stopped

**Parked in the evening of 2026-12-27,** with everything that is finished in `main` and in `build/latest`. This page holds what comes next and the open problems.

## Next, in this order

1. **[MCP](phases/mcp.md)** for our own models, step 1: built, on the branch `wave31/mcp-repairs`, not in `main`. A second look found many holes. In the last round, seven ways to name a project's file in a server's command started a changed file without a question (`npm --prefix`, `cd … && npm start`, a folder, `uv --directory`, `make -C`, a space in a path, a variable). The tests are on `wave31/mcp-look`. It joins `main` only after somebody who didn't write it says yes. The branch's own page says where it stopped.
2. **A smaller server:** begun on `wave30/smaller`, which builds on MCP. With MCP the Linux server had 9.65 of the 10 MB that the user allows, and 8.83 MB there with `--lto full`. Not all tests ran with that.
3. **Settings in four pages,** and adding files on Linux ([first look](phases/first-look.md), items 2 and 7).
4. **One OpenCode program for each machine** ([harnesses](phases/harnesses.md)), as a setting that is off at first. Measured: it saves about 300 MB with 3 threads and 1.1 GB with 8.
5. **A sandbox for commands on Linux:** [planned](phases/linux.md#a-sandbox-for-commands-a-plan), begins with a trial on a real Ubuntu.
6. **To be tried with the real thing:** a Stop in the middle of a real OpenCode or Codex reply, the settings without Save in a real window, the app on a real Linux, a PDF with each provider, [a question that waits across a restart](phases/waiting-questions.md) in each harness, a real Docker or Podman, [compacting](phases/compacting.md) with a real model and a real Ollama, and [remote servers](phases/phase-2.md) with a real second machine.

**Waits for the user's word:** a test that compares the old and the new way of removing a command's temporary folder. It makes and deletes folders of its own in the Mac's temporary folder. Until then the [sandbox](phases/sandbox.md) says "not measured" there.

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
