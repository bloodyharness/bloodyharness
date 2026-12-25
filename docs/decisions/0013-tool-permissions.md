# 0013: Tool permissions are configurable, and ask by default

Status: accepted, 2026-12-25

**Decision.**

- Every permission can be set to allow, ask or never, as a default in Settings, for a project, or for a thread.
- Ready-made modes cover common choices, including one that **never asks**.
- By default, reading in the project is free. Edits, commands and files that usually hold secrets ask, and file tools stay in the project.
- Permissions come only from the user. Files in a project can't set them.
- Threads work directly in the folder. We don't create Git worktrees.

**Why.** People and projects differ, so the user wants full control, including no questions at all. The default still asks, because a file can contain text that tricks the model, and we can't detect that reliably.

**Cost.** With questions off, a hostile file can make the model do anything the user can do. There is no sandbox yet. The app has to show clearly when a thread runs in that mode.

Details: [phase 3](../phases/phase-3.md#permissions).
