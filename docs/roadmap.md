# Roadmap

| Phase | Goal | Status |
|---|---|---|
| [1. Chat](phases/phase-1.md) | Headless server and desktop app. Set up providers, run several threads at once, streaming replies | Building |
| [3. Projects and tools](phases/phase-3.md) | Open a folder as a project, and let the model read, edit and run things in it | Built, needs its review and tests by hand |
| [App after the first test](phases/app-feedback.md) | Sidebar, message layout, queue, versions, thinking, appearance | Partly built |
| [Small features](phases/small-features.md) | Finding, tidying, writing, notifications, export, a real macOS app | Mostly released. Writing features come next |
| [Every control](phases/every-control.md) | Tests that click everything, and one rule for where the keyboard goes | Built |
| [Compacting](phases/compacting.md) | Long conversations go on by themselves when the model's limit is reached | Built, not tried with a real model |
| [2. Remote servers](phases/phase-2.md) | Set up servers on LAN, cloud or multi-hop machines over SSH, and switch between them in the app | Built, and tried by hand on macOS and Arch Linux. [One list for all machines](phases/one-list.md) is agreed, in place of switching |
| [Other coding harnesses](phases/harnesses.md) | Claude Code, OpenCode, Codex and any ACP program, run by our server and shown live | Built, and tried by hand. More ACP programs can be tried |
| [Files and terminal](phases/files-and-terminal.md) | See and change project files, and use a real terminal on the server's machine | Built, and tried by hand |
| [MCP servers](phases/mcp.md) | Tools that others wrote, for our own models | Step 1 is built, not tried with a real server or model. Questions from a server and signing in with a browser come next |
| [Public release](phases/public-release.md) | Open source on GitHub with downloads for macOS and Linux, then the AUR and other Linux stores | Being prepared |
| [Persistent agents and tasks](phases/persistent-agents.md) | Agents that live in a folder with their memory, and delegate work to each other and to coding harnesses, each task in its own thread | Built. `delegate_task` was tried with a real model, the rest wasn't yet |
| [Later](phases/later.md) | Cost tracking, attachments, search, start at login, SDK, browser, AWS | Notes |

## Order

Projects and tools come before remote servers, decided by the user on 2026-12-25. The phase numbers stay as they were.

- **Remote is useful because of tools.** Chat works the same from any machine. A remote server pays off when it works on files there.
- **Tools change the protocol the most.** It is better to do that before servers are installed on other machines and versions can differ.
- **Remote needs Linux programs,** which the user tests by hand on their own machine. Tools can be built and tested on the Mac now.
- **The risk of waiting is small.** The connection through SSH with two jumps [already works in a test](reference/experiments.md#the-bridge-over-real-ssh), and tools run on the server's machine from the start.

The reason to do it the other way round: remote servers are the smaller phase, and already work underneath.

**Before either one,** make the [changes to messages and versions](phases/phase-3.md#change-now). They get more expensive with every screen and test built on the old types.
