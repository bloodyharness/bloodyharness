# Polish before the public release

Status: being built, began 2026-12-31. The user asked for the whole app to be tried feature by feature, repaired, and made smooth.

`scripts/gallery.sh` makes pictures of every screen with pretended data, in the dark, the light and a narrow window. Look at them after each change to a screen.

## What the user reported

| Problem | Area |
|---|---|
| Subagents have no card of their own, and nothing shows which are running | Subagents |
| No right-click menu in the message box | Message box |
| The projects of a machine that isn't connected stay in the sidebar | Machines |
| A remote machine connects, but the server program for it can't be downloaded | Machines |
| The message queue seems broken, perhaps with Claude's subagents or background work | Queue |

## Areas

Each is built on a branch of its own: `polish/subagents`, `polish/box`, `polish/machines`, `polish/queue` and `polish/screens`.

## Decided

- **Subagents** get a card that says who works on what, how long, and what it does right now. While any run, a small bar above the message box names how many, and leads to them.
- **A machine that isn't connected** takes one line in the sidebar, with its state and what to do. Its projects and threads come back with the connection. A short break changes nothing, so that the list doesn't jump.
- **Motion** is short (under 200 ms), only where it explains a change, and never draws while nothing happens.
