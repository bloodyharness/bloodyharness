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
- For the desktop app on Linux, some packages that `scripts/app-on-linux.sh check` names. The server needs none of them.
- Its own provider settings and keys. `.bloodyharness/` is never committed.

Linux can be a real computer, a cloud machine or a virtual machine on the Mac. The desktop app needs one with a screen.

## Finishing a wave

1. The lead reads each branch and merges them one at a time, running the full checks after each.
2. A reviewer checks the result, and real problems are fixed.
3. The lead updates the docs, then removes the merged worktrees and branches.
   Tests that measure time carry the tag `alone` instead of `e2e`. The check runs them after all others, because they would otherwise measure how busy the computer is.
4. The lead runs `scripts/update-latest.sh`, which accepts a passed `scripts/check.sh` of exactly the same files and compiler instead of a second one, so the user always has a working version in `build/latest/`, and updates [what to test](testing-by-hand.md).

The lead doesn't wait for the end of a wave with step 4. The user wants a new version as soon as a feature is ready in both the server and the app, if no version is running. If one is, the new version waits until it is closed.

**A Mac that sleeps breaks a check.** `scripts/check.sh` ends with the tests that failed and with when the Mac slept meanwhile (`scripts/slept.sh`). A failure stays one. In the seconds between two sleeps there is often no network, so also tests that ran then can fail. `caffeinate -s` only works on mains power: without it, a Mac with an open lid sleeps a second after its cable is out. `caffeinate -is` also counts on battery, but nothing keeps a closed one awake.

Real API keys are used only by the lead, and only in the last wave. Builders use recorded streams.

## Starting programs on macOS

- **Never delete or rename a program file while a copy of it may be starting**, under any of its names. macOS checks a program by a path while it starts, and that can be the path of another hard link to the same file. If it is gone, macOS kills the program with signal 9 before it prints anything. This is why end-to-end tests keep their copies until `scripts/check.sh` ends.
- If a program vanishes without output, ask macOS: `/usr/bin/log show --last 5m --predicate 'sender == "AppleSystemPolicy"'`.
- The app starts its server again if this happens, for example during an update.
- End-to-end tests that sync models must turn prices off, or they download the price list from the internet.

## Measuring memory on macOS

Use `footprint -f bytes PID`. `ps` misses most of what counts. The app and `connect` start the server with `MallocLargeCache=0`, so macOS takes back large freed blocks: 2 MB instead of up to 116 MB after five large outputs. Only Apple's source mentions this setting, not its manual. If it goes away, only the memory use changes. The server removes it from its own environment, so commands don't get it.

**On Linux** the programs that we publish are static, and their C library gives back each large block at once: about 10 MB after five large outputs. One that `scripts/build.sh` builds uses the system's library, which keeps up to 50 MB. That isn't a leak: with `MALLOC_MMAP_THRESHOLD_=131072` it is 10 MB too, and the test sets that.

## When something odd happens

- **"cannot read safe package tree … run blood pkg fetch":** a package is missing from Blood's cache in `~/.cache/blood`. It happened once, on 2026-12-25, to all packages fetched that morning, and we don't know why. Run `blood pkg fetch` in the project. The checksums in `package.lock` make sure that the files are the same.
- **A test that fails only sometimes** isn't explained by a busy computer until we know what it was waiting for. On 2026-12-25 three such failures were real bugs, one was an event that the test had missed, and one was a queue in the server. On 2026-12-26 two were tests that relied on the order of things: one read past an event while it waited for another answer, and one needed a kill to come before an answer. To find such a cause, add a pause at the place you suspect and see whether the same message appears.
- **A program that should have ended, and stays for good, now and then:** look for a list that is searched in two steps while something moves between its parts. On 2026-12-26 a harness's program was still there 4 s after Stop. Closing marked the busy programs and then took the idle ones, and one that was looked after just in between was neither. A test that did both at once, again and again, failed every time.
