# 0013: Ask before a tool changes or runs anything

Status: proposed, 2026-12-25

**Proposal.**

- Reading, listing and searching inside the project need no permission, except for files that usually hold secrets.
- Edits and commands ask. The user can allow edits, or one exact command, for the thread or the project.
- Edits to hidden files always ask. File tools never leave the project folder.
- Threads work directly in the folder. We don't create Git worktrees.

**Why.** A file can contain text that tricks the model. We can't detect that reliably, so a person has to stand between the model and anything harmful.

**Cost.** More questions than some tools ask. An approved command can do anything the user can, because there is no sandbox yet.

Details: [phase 3](../phases/phase-3.md#permissions).
