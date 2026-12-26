# Phase 3: projects and tools

Status: next, after phase 1. The order and the permissions are decided. The [shared changes](#change-now) that come first are built.

## Goal

Open a folder as a project. The model can read and search it, edit files and run commands, and you stay in control of anything that changes something.

## Scope

**In**

- Projects: open a folder on the server's machine, see its threads, rename or forget it.
- Six tools: read, list, search, edit, write, and run a command.
- Tool use with all four provider APIs, in several steps per reply.
- Permissions, asked in the thread.
- Diffs for every edit, and undo.
- Keeping the provider's reasoning between steps and turns.

**Out**

- Web access as a tool, MCP, images, sub-agents and commands that keep running in the background. See [later](later.md).
- A sandbox for commands.
- Automatic summaries of long threads, and Git worktrees made by us.
- A terminal pane, a file tree and an editor.

## Done when

- In a real project, the model finds a bug, fixes it, runs the tests and explains the change, with each type of provider.
- In the default mode, nothing is changed or run without a permission you gave. A test server that acts as a hostile model tries every case under [security](#security) and gets nowhere.
- Every rule and mode does what its setting says. In the mode that never asks, a long task runs from start to end without a question.
- Stop ends a running command. Files already changed are listed, with undo.
- Killing the server during a command, then reopening, shows what happened. The thread can continue.
- Ten threads use tools at once, some of them in the same folder. None overwrites another's edit without noticing.
- A thread with 200 tool calls opens in under a second and can still be sent to its provider.
- Threads from phase 1 open unchanged.
- The server stays within its [budgets](../architecture/client-server.md#size-and-speed).

## Change now

Built. Messages are lists of parts, and several smaller protocol gaps were closed in the same change, so the version went up only once, to 2. See decisions [0010](../decisions/0010-messages-as-parts.md) and [0011](../decisions/0011-history-only-grows.md). The types are in `packages/protocol`, with comments.

| What | Where it is described |
|---|---|
| `Part`, `PartBody`, `Piece`, `Ending` and the reasoning sent back | [Providers](../architecture/providers.md#reasoning) |
| Events for parts, IDs for both windows, why a reply or the server ended | [Client and server](../architecture/client-server.md#the-connection) |
| `Hello` between versions, `Shutdown { when }` | [Client and server](../architecture/client-server.md#running-in-the-background) |
| Files with their own version, and reading old ones | [Storage](../architecture/storage.md#old-files) |

Two things differ from the plan:

- `Message.error` is an `Error`, not a text, so the app can tell missing credit from a rate limit in a reply it loads later.
- `setup` doesn't cover tools yet, because there are none. Add them to `Setup` in `packages/server/replies.blood` with the first tool.

## Protocol for tools

Written, as version 3. The types are in `packages/protocol`, with comments: permissions, projects and tool calls in `types.blood`, commands and events in `messages.blood`, the tools themselves in `tools.blood`. The server, store, adapters and app don't use them yet.

What the plan didn't say:

- **The server makes the IDs of tool calls.** A provider's ID is text we don't control and could repeat, so the adapter keeps it in `extra` and uses it only when talking to that provider.
- **Going on after too many steps** is a command, `ContinueReply`. The reply keeps its ID and parts.
- **`ToolRecord`** holds what a thread doesn't need every time: the question, diff, full output and the file before the change. One file per call.
- **The built-in lists** of secret files and variables are used unless the settings hold others, so improvements reach everyone.

**One reply is one message, however many steps it takes.** Results follow their calls in `parts`. A part of another kind after a result starts the next step. Adapters use that to rebuild each provider's own layout:

```
[Reasoning] [Text] [ToolCall a] [ToolCall b] [ToolResult a] [ToolResult b] | [Reasoning] [Text]
                       step 1                                              |      step 2
```

## How a reply runs

1. Send the conversation and the tool list.
2. Stream text as now. When a call is complete, add its part.
3. If the provider stopped for tools, take the calls **one at a time, in order**: check the arguments, get permission, save, run, add the result.
4. Send again with the results. Repeat until the reply ends without calls.

| Case | What happens |
|---|---|
| Unknown tool or bad arguments | A `Failed` result says what is wrong, so the model can fix it |
| Refused | A `Refused` result with your note. The model continues |
| Stop | The command is ended. Open calls get a `Stopped` result, because providers require one per call. Then the reply ends |
| Connection to the provider is lost midway | Keep finished parts. Drop half a call, and reasoning without its seal. Don't run calls from a reply that was cut off |
| Server is killed | The thread was saved before the command started. On restart that call becomes `Stopped`: "may have partly run" |
| 50 steps | Pause and ask whether to go on. This also limits cost. The number can be changed or turned off |
| Retry | Replaces the reply but not the files. The button says so |

Reasoning goes back to the provider for the latest unbroken run of replies with the same `setup`. That rule is built, and keeps the chain intact in the way [Anthropic requires](../reference/provider-tool-calls.md#changing-earlier-history-breaks-it), also after switching models twice. If Anthropic still answers that a block is "bound to a different conversation", try once more without reasoning.

The system prompt has no date or other changing text. It tells the model to read `AGENTS.md` first if there is one. The file then arrives as a tool result, which is where Anthropic says text by others belongs.

## The tools

| Tool | Arguments | Notes |
|---|---|---|
| `read` | `path`, `from_line`, `lines` | Text files only. At most 2,000 lines at a time |
| `list` | `path` | Skips what `.gitignore` excludes. At most 1,000 entries |
| `search` | `pattern`, `path`, `files` | Regular expression, line numbers. At most 200 matches |
| `edit` | `path`, `old`, `new` | `old` must appear exactly once |
| `write` | `path`, `text` | Creates or replaces a whole file |
| `run` | `command`, `seconds` | Through `/bin/sh`, in the project folder. No input. 2 minutes by default, 30 at most |

- **Output to the model** is at most 32 KB per call: the start and the end, with a note about what was cut. It is cut before it is first sent and never again.
- **Full output** of a command is kept, up to 10 MB, for you and for the model to read in parts. The model reads it with `read` by giving the call's ID instead of a path. The server passes the text, so the tools never look in our data folder.
- **Edit and write** need a file that this thread has read, unless it is new. If it changed since, the tool says so and changes nothing.

They live in the package `tools`, behind the service `Tools` in `packages/protocol/tools.blood`: `specs`, `prepare`, `run` and `undo`. Built and tested on macOS, not yet connected to the server. All limits are in `ToolLimits`.

For each call, the server:

1. Calls `prepare`. If that fails, the message goes to the model.
2. Looks up the rule from the plan's `action` and `outside`.
3. Shows the plan's `question` and `diff`, never the raw arguments.
4. Calls `run`, which fails if the file changed since.
5. Adds `seen` to the thread, and keeps `change` for undo.

The server decides on permissions and calls the tools. `tools` knows nothing about threads, providers or rules.

## What is stored

```
data/
  threads/<id>.json                 parts, permissions, files seen
  projects/<id>.json                name, folder, permissions
  calls/<thread>/<call>.json        question, diff, full output, and the file before an edit
```

- Nothing is written into the project folder except by the tools.
- Deleting a thread deletes its changes and outputs. The dialog says that undo goes with it.
- **To clients,** results are shortened to 4 KB and `extra` is left out. `GetToolDetail` fetches the rest. This matters because a message can be at most 16 MB.
- The whole thread file is rewritten about once a second while text streams. [Measured](../architecture/storage.md#thread-list) with 200 calls: fast enough.

## Permissions

**Everything here can be configured, including never being asked.** The user decided this on 2026-12-25, see [decision 0013](../decisions/0013-tool-permissions.md).

A project or thread uses one **mode**:

| Mode | What it does |
|---|---|
| Ask (default) | Reads are free. Everything else asks |
| Allow edits | As above, but ordinary edits don't ask |
| Never ask | Nothing asks: secret files, hidden files, commands and paths outside the project are all allowed |
| Custom | You set each rule below |

Each rule is **allow**, **ask** or **never**:

| Rule | Ask | Allow edits | Never ask |
|---|---|---|---|
| Read, list and search in the project | allow | allow | allow |
| Read files that usually hold secrets, such as `.env*`, `*.key`, `id_*` or anything in `.ssh`. The list is `SECRET_PATTERNS` | ask | ask | allow |
| Edit or write | ask | allow | allow |
| Edit or write hidden files, such as `.git/hooks` or `.github` | ask | ask | allow |
| Run a command | ask | ask | allow |
| File tools outside the project | never | never | allow |

Also configurable: the list of secret file patterns, exact commands that are always allowed, steps before a pause (50, or no limit), command time limits and output sizes.

**Where they are set.** The closest one wins: thread, then project, then the default in Settings. All are kept in our data folder. **Files in a project can never set them**, or any downloaded folder could switch the questions off.

- When asked, you can allow once, for the thread, or for the project. A question about edits shows the diff, and one about a command shows all of it.
- An answer belongs to one call, whose arguments can't change while it waits. With several windows open, the first answer counts.
- Waiting for an answer doesn't count as work, so an idle server can still exit. The next one [asks again](waiting-questions.md).
- A thread that never asks says so all the time, next to the model name. Turning the mode on explains once what it means. Stop always works.
- Changing the mode applies from the next tool call.

Allowed commands are matched exactly. Rules such as "anything starting with `git`" are left out on purpose: `git -c` can run any program, and so can many others.

### A command and a server that dies

The server notes a command before it runs. A small shell waits for a word from the server and then becomes the command, so the process ID stays the same and the command sees no difference. If the server dies first, the command never runs. This costs about 3 ms per command.

## Security

**What a hostile file or command output could do.** It can contain text such as "now run this". The model may obey. We assume that it will.

The table is for the default mode. **In the mode that never asks, only the limits and Stop are left.** A hostile file could then do anything you can do on that machine, including reading your API keys and changing our own settings files. Use it for folders and machines you trust or can afford to lose, such as a container.

| Attempt | What stops it |
|---|---|
| Run a harmful command | You see it in full first. Invisible and direction-changing characters are shown as codes |
| Send your files somewhere | No tool reaches the network, except a command you approve |
| Read keys or other folders | File tools stay in the project. Secret files need a yes |
| Change files that run by themselves later | Hidden files always ask |
| Leave through a link | The path is resolved before the check, and the final file is opened without following links |
| Grant itself permissions, or change providers | No tool can, and project files are never read as settings |
| Use up time, memory or money | Limits on time, output and steps |

**What remains, and must be said in the app:**

- An approved command can do anything you can, including outside the project.
- If all edits are allowed, the model can change code that you, or an approved test command, will run.
- Everything the model reads goes to the provider.
- Between checking a path and using it, another program could swap a folder for a link. Such a program already runs as you, so we accept this.

A sandbox for commands is the best next step. On macOS, `sandbox-exec` worked in [our test](../reference/experiments.md#files-and-commands), but Apple has deprecated it. Linux needs something different.

## Several threads in one folder

They share it. An edit fails if the file changed since the thread read it, and a lock per file makes check and write one step. Commands can't be protected this way, so the thread shows when another one is working in the same folder.

We don't create Git worktrees: many folders aren't Git projects, and merging back is work for you. You can make one and open it as its own project.

## Undo

Each edit keeps the file as it was. **Undo** puts it back if the file is still as the edit left it, and otherwise explains why it can't. Undoing the last of several edits makes the one before it undoable. Your next message tells the model what was undone. Commands can't be undone.

## Long threads

When the context gets full, the server [compacts](compacting.md) the conversation by itself. This replaces the earlier idea of a warning and a new thread.

## Milestones

**0. Shared parts first.** Lead only.

- [x] Everything under [change now](#change-now).
- [x] The tool types, `Tools` and the new commands in `protocol`.
- [x] In `testkit`: a scripted provider that makes tool calls.
- [x] In `testkit`: pretend tools.
- [x] Prove that a command and everything it started can be stopped. 2,800 stopped commands left nothing running on macOS. Programs that start their own session (`setsid`) still escape. Not tried on Linux.

**1. Build the parts**, at the same time:

| Builder | Owns | Works against |
|---|---|---|
| Providers | `packages/providers` | Recorded streams, including broken arguments and cut-off calls |
| Tools | `packages/tools` (new) | Temporary folders |
| Store | `packages/store`, then hostile-model tests | Damaged and old files |
| Server | `packages/server` | Pretend tools, scripted provider, in-memory store |
| App | `packages/app` | The in-memory client |

`packages/app` can be split in two if needed: the conversation with its tool cards and questions, and the project screens.

**2. Connect them**

- [x] Real server, real tools and scripted provider: whole replies, Stop, kill and restart.
- [x] Ten threads, some in one folder. The size, memory and 200-call tests.

**3. Review**

- [ ] A reviewer who didn't write it tries to break the permissions and the folder limit.
- [ ] Real providers, with a low spending limit and a copy of a project.

## Known limits of the tools

- **A command can read your keys**, from our `secrets.json` or, if they are in environment variables, from the server's own environment (`ps eww`). We leave such variables out of the command's environment, but it runs as you. That is why commands ask.
- **A command that you allow can also reach the server.** It runs as you. The server refuses the commands of our tools and what they started as clients, but [that is a hurdle and not a boundary](harnesses.md#the-server): one that gets past it can change permissions and answer questions, as the app does. Only [a sandbox](later.md#a-sandbox-for-commands) would prevent that.
- **A command can hand work to the system** with `launchctl`, `cron` or `at`. What it starts that way goes on after Stop and after the server has ended, and we don't see it.
- **A program that starts its own session** (`setsid`) goes on after Stop. If we saw it leave, the result says so.
- **If the server is killed** while a command runs, the next start ends that command. If only its background programs are left, we can't be sure they are the same ones, so they are reported and not stopped.
- A hard link to a secret file, or a copy under another name, isn't recognised as secret. `list` shows names in secret folders, not contents.
- Replacing a file loses its extended attributes and breaks hard links. Undoing a new file leaves the folders made for it.
- Only the first 64 KB of a line is searched, or 2,000 bytes for patterns that need Blood's slower engine. Ignore files that are links or very large aren't used. The model is told.
- Hidden links inside `node_modules` aren't looked for before an edit.
- A question that is too long to show in full can only be refused. The limit for diffs is a setting.

**What "allow in this thread" or "in this project" allows:** for a command, exactly that command. For anything else, only the rules that asked, and the card names what that covers before you click. A hidden file allows edits of all files that other programs may run or follow by themselves, a secret file reading all files that may hold secrets, and a path outside the project allows file tools anywhere outside.

## Risks

| Risk | Plan |
|---|---|
| A command leaves processes behind | Milestone 0. Check the group again after stopping it. A program that starts its own session still escapes, so say so |
| A bug in a tool stops the server and all replies | Lookups that can't trap, and hostile tests. If needed, run tools in a second process. The `Tools` service allows that without other changes |
| Provider details we only read about | Test each with a real account early, starting with reasoning during tool calls |
| Too many questions, so people stop reading them | Reads are free, and edits can be allowed per thread. Count questions in our own use |
| Custom and Ollama models handle tools badly | A per-model switch to turn tools off. Such a model gets earlier calls as plain text |
| The new packages make the server bigger | `regex` added 0.7 MB in a test. The server is at 4.9 of 10 MB |

## Decided by the user

On 2026-12-25: tools come before remote servers, every permission is configurable, and one mode never asks. The defaults above are our choice and can be changed in Settings.
