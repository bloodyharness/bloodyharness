# bloodyharness knowledge base

Everything we know, plan and decide about the project lives here.

bloodyharness is a native AI harness for macOS and Linux, written in Blood. You chat with models from several providers in threads. They can also work on your project folders, on this machine or a remote one.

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

1. [Where we stopped](next.md), and what comes next
2. [Roadmap](roadmap.md)
3. [Architecture overview](architecture/overview.md)

Being built: [projects and tools](phases/phase-3.md), [changes after the first test](phases/app-feedback.md) and [small features](phases/small-features.md). Built except for harnesses and dropping: [images and files in messages](phases/attachments.md). Built, and tried by hand: [remote servers](phases/phase-2.md), [containers as machines](phases/containers.md) and [Linux](phases/linux.md), with what we know of each part. Tests that click [every control](phases/every-control.md), and the rule for where the keyboard goes. Built: [changes](phases/changes.md), [one list for all machines](phases/one-list.md) and [updates](phases/updates.md). Built, but not tried with real harnesses yet: [questions that wait across a restart](phases/waiting-questions.md). Being built: [a sandbox for commands](phases/sandbox.md). Built: [files by name in a message](phases/names-in-messages.md). Waits for decisions: [a first look at the app](phases/first-look.md) as a newcomer. Being built: the [polish before the release](phases/polish.md). Being prepared: the [public release](phases/public-release.md). Built, but not tried with real models yet: [persistent agents and tasks](phases/persistent-agents.md). Ideas after that: [later](phases/later.md).

Architecture topics: [overview](architecture/overview.md), [client and server](architecture/client-server.md), [concurrency](architecture/concurrency.md), [storage](architecture/storage.md), [JSON](architecture/json.md), [providers](architecture/providers.md).

Writing code: [Blood patterns that worked](reference/blood-patterns.md).

Testing by hand: [what to test](testing-by-hand.md).

Trying the app without a real key: [the mock OpenAI server](reference/mock-openai.md).

Facts we checked: [what Blood offers](reference/blood-capabilities.md), [tool calls in each provider's API](reference/provider-tool-calls.md), [experiments for phases 2 and 3](reference/experiments.md).

## Keeping it useful

- Each fact has one home. Link to it instead of repeating it.
- One topic per file, with lowercase-hyphenated names.
- Update the docs in the same change as the code they describe.
- Mark anything planned but not built as planned.
- Add new pages to this index, or to the index of their folder.
