# Roadmap

| Phase | Goal | Status |
|---|---|---|
| [1. Chat](phases/phase-1.md) | Headless server and desktop app. Set up providers, run several threads at once, streaming replies | Planning |
| 2. Remote server | Set up servers on LAN, cloud or multi-hop machines over SSH, and switch between them in the app | Idea |
| 3. Browser | Use the same interface from a web browser | Idea |
| 4. Projects and tools | Open a folder as a project, and let the model read, edit and run things in it | Idea |
| 5. SDK | Let other programs use the headless server | Idea |

Phases 2 to 5 aren't planned in detail, and their order can change. Phase 1 only has to avoid blocking them. How it does that is in [client and server](architecture/client-server.md).

Unscheduled ideas: start the server at login, AWS (Bedrock) hosting, Markdown and code highlighting, attachments, search, token and cost tracking, MCP, installers.
