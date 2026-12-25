# bloodyharness knowledge base

Everything we know, plan and decide about the project lives here.

bloodyharness is a native AI harness for macOS and Linux, written in Blood. You chat with models from several providers in threads. Later, it will also work on your project folders, on this machine or a remote one.

## Where things are

| Folder or file | Holds | Changes when |
|---|---|---|
| [roadmap.md](roadmap.md) | The phases, in order | Priorities change |
| [ways-of-working.md](ways-of-working.md) | How several agents build this together | We learn a better way |
| [phases/](phases/) | Scope, milestones and finish line for each phase | Work is planned or completed |
| [architecture/](architecture/) | How the system is designed | The design changes |
| [decisions/](decisions/README.md) | What we chose and why | We make or reverse a choice |
| [reference/](reference/) | Facts about outside things, such as Blood's packages | We learn or re-check something |

## Start here

1. [Roadmap](roadmap.md)
2. [Architecture overview](architecture/overview.md)
3. [Phase 1](phases/phase-1.md), the current phase

Architecture topics: [overview](architecture/overview.md), [client and server](architecture/client-server.md), [concurrency](architecture/concurrency.md), [storage](architecture/storage.md), [providers](architecture/providers.md).

Writing code: [Blood patterns that worked](reference/blood-patterns.md).

## Keeping it useful

- Each fact has one home. Link to it instead of repeating it.
- One topic per file, with lowercase-hyphenated names.
- Update the docs in the same change as the code they describe.
- Mark anything planned but not built as planned.
- Add new pages to this index, or to the index of their folder.
