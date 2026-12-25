# Roadmap

| Phase | Goal | Status |
|---|---|---|
| [1. Chat](phases/phase-1.md) | Headless server and desktop app. Set up providers, run several threads at once, streaming replies | Building |
| [3. Projects and tools](phases/phase-3.md) | Open a folder as a project, and let the model read, edit and run things in it | Proposed, next |
| [2. Remote servers](phases/phase-2.md) | Set up servers on LAN, cloud or multi-hop machines over SSH, and switch between them in the app | Proposed, after that |
| [Later](phases/later.md) | Cost tracking, installers, attachments, search, start at login, SDK, MCP, browser, AWS | Notes |

## Order

We recommend projects and tools before remote servers. The numbers stay until that is decided.

- **Remote is useful because of tools.** Chat works the same from any machine. A remote server pays off when it works on files there.
- **Tools change the protocol the most.** It is better to do that before servers are installed on other machines and versions can differ.
- **Remote needs Linux programs,** and we have no Linux machine yet. Tools can be built and tested on the Mac now.
- **The risk of waiting is small.** The connection through SSH with two jumps [already works in a test](reference/experiments.md#the-bridge-over-real-ssh), and tools run on the server's machine from the start.

The reason to do it the other way round: remote servers are the smaller phase, and already work underneath.

**Before either one,** make the [changes to messages and versions](phases/phase-3.md#change-now). They get more expensive with every screen and test built on the old types.
