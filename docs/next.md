# Where we stopped

**Parked in the evening of 2026-12-27,** with everything that is finished in `main` and in `build/latest`. This page holds what comes next and the open problems.

## Next, in this order

1. **[MCP](phases/mcp.md)** for our own models, step 1: built, on the branch `wave31/mcp-repairs` (a78c335), not in `main`. A second look found many holes. All 23 of its tests pass now, but the reviewer hasn't read the last repairs. Begin with that: it joins `main` only after somebody who didn't write it says yes. The page on that branch says where it stopped. To decide: in "Never asks" a project's MCP servers start without a question, while harnesses still ask about what a project brings. The Linux server has 9.85 of 10 MB with it.
2. **A smaller server,** needed before MCP leaves room for anything else: begun on `wave30/smaller` (ed3ef04), not yet on top of the MCP repairs. It saves 0.36 MB on Linux, and `--lto full` would save 0.45 MB more. The tests of the packages and end to end haven't run on that state.
3. **Settings in four pages,** and adding files on Linux ([first look](phases/first-look.md), items 2 and 7).
4. **One OpenCode program for each machine** ([harnesses](phases/harnesses.md)), as a setting that is off at first. Measured: it saves about 300 MB with 3 threads and 1.1 GB with 8.
5. **A sandbox for commands on Linux:** [planned](phases/linux.md#a-sandbox-for-commands-a-plan), begins with a trial on a real Ubuntu.
6. **To be tried with the real thing:** a Stop in the middle of a real OpenCode or Codex reply, the settings without Save in a real window, the app on a real Linux, a PDF with each provider, [a question that waits across a restart](phases/waiting-questions.md) in each harness, a real Docker or Podman, [compacting](phases/compacting.md) with a real model and a real Ollama, and [remote servers](phases/phase-2.md) with a real second machine.

**Waits for the user's word:** a test that compares the old and the new way of removing a command's temporary folder. It makes and deletes folders of its own in the Mac's temporary folder. Until then the [sandbox](phases/sandbox.md) says "not measured" there.

## Open problems

- **Tests that failed once and passed alone:** "a Codex that goes on after its reply shows as working, and Stop ends it", in a full run on the MCP branch on 2026-12-27. The cause isn't known.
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
