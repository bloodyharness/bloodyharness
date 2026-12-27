# Where we stopped

Work goes on since the evening of 2026-12-25. This page holds the open problems.

## Next, in this order

As of 2026-12-27, in the morning. Released since the evening before: [Undo this file](phases/changes.md#undo-this-file) and the repairs from its review, "Open folder" and text that isn't cut off on Linux, MCP tools, subagents and forms of Codex and Claude Code, deleting for good only what was seen, and [questions that wait across a restart](phases/waiting-questions.md).

1. **[Files by name in a message](phases/names-in-messages.md):** typing `@` offers the project's files, for our own models and for harnesses, on every machine. Being tested.
2. **[Other coding harnesses](phases/harnesses.md):** going back with the files in OpenCode is being tested. So are, for Codex, the limits of the plan, typed answers in forms and its own compacting, and pictures and files in messages for all harnesses. Then "Add to this reply" for a message in the queue, and going back in Codex.
3. **[Containers as machines](phases/containers.md):** one can be found, installed into and worked in, tested with a pretend Docker only. Left: a container that was made anew, and "Start…". Whether containers may be called ready depends on [three trials with a real one](testing-by-hand.md#new-containers).
4. **[Images and files in messages](phases/attachments.md):** text files and pictures are built. PDF and HEIC are next. No picture was sent to a real provider yet, so someone with keys should send one small one to each.
5. **[A sandbox for commands](phases/sandbox.md):** tried on macOS, not built. Three questions there are for you.
6. **To be tried with the real thing:** [a question that waits across a restart](phases/waiting-questions.md) in each harness, a real Docker or Podman, [compacting](phases/compacting.md) with a real model and a real Ollama, and [remote servers](phases/phase-2.md) with a real second machine.

## Open problems

- **After a crash of the server during a command**, the next start now ends all of it on a Mac, also what is just being started. Two gaps remain. On Linux, a process that starts another one while it is being ended can leave that one running. And if the command's shell is already gone, the rest isn't recognised, only named in the call's result.
- **Notifications** were refused by macOS for a test app with an ad hoc signature, without asking the user. They may need a real signature.
- **A crash loses the usage record** of the request that was under way.
- **HTTPS** brings the server to 18 to 19 MB of memory, close to the limit of 20 MB.

- **Files can't be dropped on the window.** Blood 0.0.22 has no event for that in `ui`. We ask Blood for it, and until then files are pasted, chosen or named by their path. Choosing files and copied files don't exist in `ui.desktop` on Linux either.

## Never tried

Real provider accounts, a real second machine in the one list, the real keychain, updating a harness for real, PDFs on Linux, a PDF or a picture with a real provider, and Codex and OpenCode with the user's own login.

## Good to know

- For Claude Opus 4.6 to 4.8 and Sonnet 4.6, asking to see the thinking also turns it on, which costs more tokens.
- Prices come from models.dev as one file, so the site doesn't learn which providers you use. Where a price isn't certain, there is none.
- The parked branches can be deleted once their work is done or given up.
