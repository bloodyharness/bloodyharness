# Ways of working

Several agents build at the same time, each in its own Git worktree.

## Roles

- **Lead** (the main Claude session): writes the shared interfaces, hands out work, merges, and updates these docs.
- **Builders** (sub-agents, up to five at once): each builds one area with its tests, on its own branch.
- **Reviewers** (fresh sub-agents): check finished work they didn't write.

## Rules

1. **One worktree and one branch per builder**, named `wave1/store` and so on. Builders commit to their own branch only.
2. **Each builder changes only its own packages or files.** That is what keeps merges easy.
3. **Shared files belong to the lead:** `packages/protocol`, package and workspace manifests, `package.lock` and `docs/`. Builders ask for changes in their report.
4. **Interfaces first.** A wave starts from a commit where the shared types are written and checked.
5. **Green before merging:** `blood check` and `blood test` pass in the worktree.
6. **A stuck builder stops and reports.** It doesn't work around someone else's code.

## Waves for phase 1

**Wave 0: foundations.** Lead only, because everything else depends on it.

- Finish milestone 0: window prototype, detached server, cancelling one stream.
- Workspace, `protocol` and service interfaces.
- Stand-ins in `packages/testkit`: an in-memory store and a scripted provider. The app builder makes its own in-memory client.

**Wave 1: build the parts.**

| Builder | Owns |
|---|---|
| Store | `packages/store` |
| Providers A | Shared streaming, `openai_responses`, `openai_chat`, Azure hosting |
| Providers B | `anthropic`, `google_interactions`, Google Cloud hosting, sign-in by command |
| Server | `packages/server`, using an in-memory store and the scripted provider |
| App | `packages/app` and `packages/desktop`, using the in-memory client |

**Wave 2: connect the parts.**

| Builder | Owns |
|---|---|
| Client | `packages/client`: start on demand, version check, reconnect |
| Model sync | Model lists, custom models, model settings |
| Settings | Settings screens in `packages/app/settings` |
| End-to-end tests | The real server: ten threads at once, killing it midway, size and speed budgets |

**Wave 3: finish.** Reviewers check correctness, security, and speed and size. Builders fix what they find. Then real providers on the Mac, and Linux.

## Working on another machine

Day-to-day work and tests happen on the Mac. To continue on Linux, clone the repository there and start an agent in it. These docs carry the plan, so keep them current: the conversation history doesn't travel with the clone.

A new machine needs:

- The repository on a Git host both machines can reach. It has no remote yet.
- The Blood version pinned in `workspace.blood`.
- For the desktop app on Linux, the graphics packages in [Blood capabilities](reference/blood-capabilities.md#limits). The server needs none of them.
- Its own provider settings and keys. `.bloodyharness/` is never committed.

Linux can be a real computer, a cloud machine or a virtual machine on the Mac. The desktop app needs one with a screen.

## Finishing a wave

1. The lead reads each branch and merges them one at a time, running the full checks after each.
2. A reviewer checks the result, and real problems are fixed.
3. The lead updates the docs, then removes the merged worktrees and branches.
4. The lead runs `scripts/update-latest.sh`, so the user always has a working version in `build/latest/`, and updates [what to test](testing-by-hand.md).

Real API keys are used only by the lead, and only in the last wave. Builders use recorded streams.
