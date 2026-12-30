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

## Built

- **Subagents:** `packages/app/crew.blood` has the card and the bar. A harness's call says with `starts` which subagent it began, and that subagent's own calls have the same in `by`. `started_at` says since when a call runs. Without it, no time is shown.
  - A subagent's own calls are listed on its card, not in the conversation. Closed, the card gives their number and the newest one. Questions always stay in the conversation, and the card and the bar lead to them.
  - What a subagent of a subagent does is on the outermost card. A subagent of OpenCode in the background counts as working until its report arrives.
- **The server on another machine:** that machine downloads it itself, see [client and server](../architecture/client-server.md#programs-for-other-machines). Nothing can be downloaded before the first release is published.
- **After a crash:** commands carry a mark, so nothing that they started stays behind.
- **A machine that isn't connected:** see [one list](one-list.md). Its line has its name, its state and what to do. It comes after 10 seconds without a connection. One that the user disconnected has none.
- **An app from a checkout** had no servers for other machines, so nothing could be installed there. `scripts/install-dev.sh` builds and brings them now.
- **The menu in text fields:** Cut, Copy, Paste and Select all, by right-click or Shift+F10. Notes and answers on cards have none yet.
- **Choosing files on Linux** goes through `zenity` or `kdialog`. Without either there is no button. Tried with stand-ins only.
- **The queue** goes on beside what a harness leaves in the background, and into a reply of which only subagents still work. Before, the next message always asked whether to end the background work, and a no paused the queue. See [Claude Code](harnesses.md).
- **Motion:** menus, dialogs, the palette and tips fade in for 0.12 s, switches slide, and closing is immediate.
- **Letters that the font lacks,** on Linux: each script, such as Devanagari, gets an installed font that has it, found once through Fontconfig (`packages/app/scripts.blood`). `ui` itself looks in one other font only, and doesn't join letters there.
- **The keyboard's ring** shows only after a key was used to move, and goes with the next click.
