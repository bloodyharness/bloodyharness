# Files and terminal

Status: in the pipeline, 2026-12-25. Asked for by the user. The parts marked "to try" need an experiment before we plan them in detail.

## Goal

See and change a project's files, and use a real terminal, in the app. Both work on the server's machine, so they work the same on this computer and through SSH.

## Files

- [ ] **A tree** of the project's folder beside the conversation. It can be hidden, and reads each folder only when it is opened. Files that Git ignores are dimmed.
- [ ] **Open** a file with its language's colours, line numbers and find. Images are shown. Very large and binary files say so, and aren't loaded whole.
- [ ] **Edit and save.** If the file changed in the meantime, for example by the model, the app shows the difference and asks. It never overwrites silently.
- [ ] **New, rename, move, copy, delete.** Deleting moves to the Trash where the system has one, and otherwise asks first.
- [ ] **What the model changed** is marked in the tree, with its difference, and can be undone as in the cards.
- [ ] **From file to message:** put a file or some lines into the message box, and open a file from a tool card at the right line.
- [ ] Changes from outside appear by themselves.

## Terminal

- [ ] **A real terminal**, not only commands with output: your own shell, colours, `vim`, `top`, password questions, Ctrl+C, and the right size when the window changes.
- [ ] **Several at once**, as tabs below the conversation, starting in the project's folder.
- [ ] **It goes on when the app closes**, like a reply does. Opening the app again shows it with what it printed before, up to a limit.
- [ ] Select, copy, paste, search, and links that can be clicked.
- [ ] **From terminal to message:** put selected output into the message box.
- [ ] A plain way for one command: type it, see its output live.

To reach another machine you use that machine's server in the app, or type `ssh` in the terminal.

## Decided

- **The server does the work**, the app only shows it. So nothing extra is needed for remote machines, and no new port.
- **What you do yourself asks no permission.** Permission questions are for models. A model can't see or use your terminal and your unsaved files, unless you put something into a message.
- The model's file tools notice that you changed a file, as they do today, and read it again.
- Nothing from a terminal is stored in threads, reports or logs. Its past output is kept only in memory.
- Files that usually hold secrets can be opened by you, but never appear in a message by themselves.

## To try first

| Question | Why |
|---|---|
| Starting a program in a pseudo-terminal from Blood | We found nothing ready-made for it. The system's own functions can be called, as `packages/system` does |
| Showing a terminal's screen | Blood has a package for escape sequences, but we found no finished terminal screen. Either we write one, tested with a public set of cases, or use a proven library such as libvterm. Its size, licence and safety decide |
| Drawing it fast enough | Output such as `yes` or a large build must not slow the app or a reply. The server sends the newest screen, not every byte |
| Editing long files | Our message box was built for short text. An editor needs another way to hold and draw 100,000 lines |

A terminal prints text from anywhere, so escape sequences count as hostile: no writing to the clipboard, no opening of links and no answers typed back without you.

## Order

1. Seeing files, then changing them. It needs little that is new.
2. The experiments for the terminal.
3. The terminal.
4. A better editor, as far as you miss it. For large changes, "Open in editor" stays the way.

It comes after the [small features](small-features.md) and the screens for [remote servers](phase-2.md). Seeing files can be built at the same time as [other harnesses](harnesses.md), since it touches other code. The [sandbox](later.md#a-sandbox-for-commands) doesn't apply to your own terminal.
