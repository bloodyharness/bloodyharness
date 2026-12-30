# Where we stopped

**Parked in the evening of 2026-12-27,** with everything that is finished in `main` and in `build/latest`. This page holds what comes next and the open problems.

## Next, in this order

1. **[MCP](phases/mcp.md)** for our own models: step 1 is in `main`, after a second look that said yes. Never tried with a real server or a real model: the steps are in [testing by hand](testing-by-hand.md). Then questions from a server, and signing in with a browser.
2. **A smaller server** is done: 9,008,408 bytes for Linux on x86-64, so 991,592 are left ([size](architecture/client-server.md#the-size-today), with what could still be saved). The servers for Linux and for a Mac with Intel were built and measured, but never started on such a machine.
3. **Settings in four pages,** and adding files on Linux ([first look](phases/first-look.md), items 2 and 7).
4. **One OpenCode program for each machine** ([harnesses](phases/harnesses.md)), as a setting that is off at first. Measured: it saves about 300 MB with 3 threads and 1.1 GB with 8.
5. **A sandbox for commands on Linux:** [planned](phases/linux.md#a-sandbox-for-commands-a-plan), begins with a trial on a real Ubuntu.
6. **[The public release](phases/public-release.md):** TLS is done. The files for visitors, the script and the packages come next.
7. **To be tried with the real thing:** what [the user hasn't reported yet](#tried-by-the-user), a Stop in the middle of a real OpenCode or Codex reply, and [a question that waits across a restart](phases/waiting-questions.md) in each harness.

**Waits for the user's word:** a test that compares the old and the new way of removing a command's temporary folder. It makes and deletes folders of its own in the Mac's temporary folder. Until then the [sandbox](phases/sandbox.md) says "not measured" there.

## Open problems

- **A late piece of Codex's old text can begin the next reply.** Text that comes before the new turn has an ID isn't compared with a turn, so what is left of the old one is taken for the new (`packages/harnesses/codex_turn.blood`, `Codex.pass_on` with an empty `g.turn`). It made "a Codex that goes on after its reply shows as working, and Stop ends it" fail once in a full run. Alone and with load it passed 48 of 48 times. With a practice Codex that sends one more piece just before it takes the new message, it fails each time. **The repair:** drop such text until the new turn is known.
- **After a crash of the server during a command**, the next start now ends all of it, also what is just being started and what lost its shell: commands carry the same mark as harnesses, see [harnesses.md](phases/harnesses.md). One gap remains: a process whose environment was cleaned (`env -i`, `sudo`), or on macOS one of Apple's own programs, isn't recognised if whoever started it has already ended. It is only named in the call's result.
- **Notifications** were refused by macOS for a test app with an ad hoc signature, without asking the user. They may need a real signature.

- **Files can't be dropped on the window.** Blood 0.0.22 has no event for that in `ui`. We ask Blood for it, and until then files are pasted, chosen or named by their path. Choosing files and copied files don't exist in `ui.desktop` on Linux either.

## Later

- **A way to search Settings** ([first look](phases/first-look.md), item 15). The pages are many and a setting seen once is hard to find again. A search field that finds the lines of all pages, and the palette (Ctrl+K) could offer them too. Not in the first look's hashes.

## Tried by the user

By 2026-12-28, by hand on macOS and Arch Linux: chat, harnesses, remote machines, containers, containers on remote machines, files and terminals. All of it worked.

**Not reported, so ask before relying on it:** MCP with a real server, updating a harness for real, compacting, the keychain, a PDF or a picture with each provider, and Ubuntu.

## Good to know

- For Claude Opus 4.6 to 4.8 and Sonnet 4.6, asking to see the thinking also turns it on, which costs more tokens.
- Prices come from models.dev as one file, so the site doesn't learn which providers you use. Where a price isn't certain, there is none.
- The parked branches can be deleted once their work is done or given up.
