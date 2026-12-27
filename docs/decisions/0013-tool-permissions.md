# 0013: Tool permissions are configurable, and ask by default

Status: accepted, 2026-12-25

**Decision.**

- Every permission can be set to allow, ask or never, as a default in Settings, for a project, or for a thread.
- Ready-made modes cover common choices, including one that **never asks**.
- By default, reading in the project is free. Edits, commands and files that usually hold secrets ask, and file tools stay in the project.
- Permissions come only from the user. Files in a project can't set them.
- Only the mode that never asks removes the protections (secret names and variables). Even there, a command never gets the variables that hold our accounts' keys. Custom rules that allow everything keep them.
- A file counts as hidden if its real path has a name with a dot, is on the list of places that run by themselves, is in or completes a Git repository, or is reached by a hidden link in the project. If we can't be sure, we ask.
- A project belongs to one folder, known by its file ID. If another folder takes its place, tools refuse until the user opens it again.
- The home folder, `/` and folders that hold the home folder open only after a warning.
- Threads work directly in the folder. We don't create Git worktrees.

**Why.** People and projects differ, so the user wants full control, including no questions at all. The default still asks, because a file can contain text that tricks the model, and we can't detect that reliably.

**Cost.** With questions off, a hostile file can make the model do anything the user can do. On macOS, [a sandbox for commands](../phases/sandbox.md) limits that where the user turns it on. The app names the mode that a thread runs in, in the same style for every mode, as the user wants.

Details: [phase 3](../phases/phase-3.md#permissions).
