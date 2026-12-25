# Phase 3: projects and tools

Status: next, after phase 1. The order and the permissions are decided. The [shared changes](#change-now) come first and are being built.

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

These touch types that five packages share. There are no users yet, so change them in one go, before the settings and end-to-end work grows on top. See decisions [0010](../decisions/0010-messages-as-parts.md) and [0011](../decisions/0011-history-only-grows.md).

**Yes, `Message.text` should become a list of parts.**

```blood
/// One piece of a message. The order is the order the provider sent or received it in.
@derive(std.Json, Eq, Show)
pub struct Part {
    pub body: PartBody
    /// A JSON object that only the adapter that made it reads: sealed reasoning, item IDs, `phase`.
    /// Stored exactly. Never sent to clients.
    pub extra: Option<str> = .None
}

@derive(std.Json, Eq, Show)
pub enum PartBody {
    Text { text: str },
    /// The summary the provider gives us, often empty.
    Reasoning { text: str },
}

pub struct Message {
    // `text` goes. The rest stays, plus:
    pub parts: Vec<Part> = []
    /// A hash of the account, model, system prompt, tools and extra request fields used for this
    /// reply. Empty for user messages.
    pub setup: str = ""
}
```

| Where | Change |
|---|---|
| `Event.TextAdded` | Add `part: u64`, the part's index. `at` then counts bytes within that part |
| `Event` | Add `PartSet { thread_id, message_id, part: u64, value: Part }`: a new part, or a replacement |
| `ChatMessage` | `parts: Vec<Part>` instead of `text`, plus `setup: str` |
| `ChatRequest` | Add `setup: str`, for this request |
| `Provider.stream` | The callback receives a `Piece`. It returns `Ending { finish: Finish, usage: Option<Usage> }` |
| `Hello` | Always answered with `Welcome`, even when versions differ. Until they match, only `Shutdown` works. Now the server's version is only inside an error sentence |
| `Shutdown` | Add `when: ShutdownWhen = .Now`, with `Now` and `WhenQuiet` (let replies finish, start no new ones) |
| `store` | Its own `FILE_VERSION`. Files now use `protocol.VERSION`, so a new command would make every file look newer |

```blood
pub enum Piece {
    /// More of the text part being written. Starts one if there is none.
    Text { text: str },
    /// The text part is complete.
    EndText { extra: Option<str> },
    /// Any other part, once it is complete.
    Whole { part: Part },
}
pub struct Usage { pub input_tokens: u64 = 0, pub output_tokens: u64 = 0 }
```

- **Old files:** `store` reads `text` as one text part. It must also drop the old field when saving. Otherwise the rule "keep unknown fields" writes it back beside `parts` forever.
- **The adapters** may return only text at first. Storing reasoning already in phase 1 would help Google and Anthropic chats, and is the first thing to add.
- **A rule for the docs:** `hello`, `server.status` and `server.shutdown` never change, so any two versions can talk about upgrading. A new optional field doesn't raise the version. A new variant that the server sends does, because older clients [can't read the message at all](../reference/experiments.md#json-for-message-parts).

**Not now:** tool parts, projects and permissions. They only add to the above.

## Protocol for tools

Raises the protocol version to 2.

```blood
// More PartBody variants
ToolCall { id: str, tool: str, arguments: str, state: ToolState },
ToolResult { id: str, output: str, outcome: ToolOutcome, cut: bool },

pub enum ToolState { Waiting, Running, Finished }
pub enum ToolOutcome { Done, Failed, Refused, Stopped }
pub enum Rule { Allow, Ask, Never }
pub enum Mode { Ask, AllowEdits, NeverAsk, Custom }
/// `.None` anywhere means: use the next level, from thread to project to Settings.
pub struct Permissions {
    pub mode: Option<Mode> = .None
    /// Used in `Custom` mode.
    pub read: Option<Rule> = .None
    pub read_secret: Option<Rule> = .None
    pub edit: Option<Rule> = .None
    pub edit_hidden: Option<Rule> = .None
    pub run: Option<Rule> = .None
    pub outside: Option<Rule> = .None
    /// Exact commands that never ask.
    pub commands: Vec<str> = []
}
pub enum Answer { Allow, AllowInThread, AllowInProject, Refuse { note: str } }

pub struct Project { pub id: str, pub name: str, pub path: str, pub permissions: Permissions = Permissions {}, pub created_at: i64 = 0 }
/// Fetched when a tool call is opened, so threads stay small.
pub struct ToolDetail { pub question: str = "", pub diff: str = "", pub output: str = "", pub can_undo: bool = false }
```

| Kind | Added |
|---|---|
| Commands | `ListProjects`, `OpenProject { path }`, `RenameProject`, `ForgetProject`, `ListFolders { path }`, `AnswerTool { thread_id, call_id, answer }`, `GetToolDetail { thread_id, call_id }`, `UndoEdit { thread_id, call_id }`, `SetThreadPermissions`, `SetProjectPermissions` |
| Existing types | `CreateThread`, `Thread` and `ThreadSummary` get `project_id: Option<str>`. `Thread` and `Settings` get `permissions`, and `Settings` gets the tool limits and secret file patterns. `ThreadState` gets `Waiting`. `Finish` gets `ToolCalls`. `ModelSettings` gets `tools: Option<bool>`, to turn tools off for one model |
| Events | `ProjectsChanged` |

`ListFolders` is for the folder picker. It works the same for a remote server, where the app can't see the disk.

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

Reasoning goes back to the provider for the latest unbroken run of replies with the same `setup`. That rule keeps the chain intact in the way [Anthropic requires](../reference/provider-tool-calls.md#changing-earlier-history-breaks-it), also after switching models twice. If Anthropic still answers that a block is "bound to a different conversation", try once more without reasoning.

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
- **Full output** of a command is kept, up to 10 MB, for you and for the model to read in parts.
- **Edit and write** need a file that this thread has read, unless it is new. If it changed since, the tool says so and changes nothing.

They live in a new package, `tools`, behind a service in `protocol`:

```blood
pub shareable service Tools {
    fn specs() -> Vec<ToolSpec>
    /// Checks a call and works out what to ask. Changes nothing.
    fn prepare(place: ToolPlace, tool: str, arguments: str) -> ToolPlan fails { Error }
    /// Does exactly what was planned, or fails if the file changed in between.
    fn run(plan: ToolPlan, cancel: std.tasks.CancelToken) -> ToolRun fails { Error }
    fn undo(place: ToolPlace, change: FileChange) fails { Error }
}
pub struct ToolSpec { pub name: str, pub description: str, pub schema: str }
/// `root` is the project's real path. File tools leave it only if `outside` is set. `seen` holds the files this thread has read.
pub struct ToolPlace { pub root: str, pub outside: bool = false, pub secret_patterns: Vec<str>, pub seen: Vec<SeenFile> }
pub struct SeenFile { pub path: str, pub hash: str }
/// What a call would do. The server looks up the rule for it.
pub enum Action { Read, ReadSecret { path: str }, Edit { path: str, hidden: bool }, Command { text: str } }
pub struct ToolPlan { pub tool: str, pub arguments: str, pub root: str, pub action: Action, pub outside: bool = false, pub diff: str = "", pub before_hash: str = "" }
pub struct FileChange { pub path: str, pub before: Option<str>, pub after_hash: str }
pub struct ToolRun { pub output: str, pub full: Option<str>, pub failed: bool, pub change: Option<FileChange>, pub seen: Vec<SeenFile> }
```

The server decides on permissions and calls the tools. `tools` knows nothing about threads, providers or rules.

## What is stored

```
data/
  threads/<id>.json                 parts, permissions, files seen
  projects/<id>.json                name, folder, permissions
  changes/<thread>/<call>.json      the file before an edit, for diffs and undo
  outputs/<thread>/<call>.txt       full command output
```

- Nothing is written into the project folder except by the tools.
- Deleting a thread deletes its changes and outputs. The dialog says that undo goes with it.
- **To clients,** results are shortened to 4 KB and `extra` is left out. `GetToolDetail` fetches the rest. This matters because a message can be at most 16 MB.
- The whole thread file is still rewritten about once a second while text streams. Measure this with 200 calls. If it is slow, keep the unfinished reply in a file of its own. That would change only `store`.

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
| Read files that usually hold secrets: `.env*`, `*.pem`, `*.key`, `id_*` | ask | ask | allow |
| Edit or write | ask | allow | allow |
| Edit or write hidden files, such as `.git/hooks` or `.github` | ask | ask | allow |
| Run a command | ask | ask | allow |
| File tools outside the project | never | never | allow |

Also configurable: the list of secret file patterns, exact commands that are always allowed, steps before a pause (50, or no limit), command time limits and output sizes.

**Where they are set.** The closest one wins: thread, then project, then the default in Settings. All are kept in our data folder. **Files in a project can never set them**, or any downloaded folder could switch the questions off.

- When asked, you can allow once, for the thread, or for the project. A question about edits shows the diff, and one about a command shows all of it.
- An answer belongs to one call, whose arguments can't change while it waits. With several windows open, the first answer counts.
- Waiting for an answer doesn't count as work, so an idle server can still exit. The call then ends as `Stopped`.
- A thread that never asks says so all the time, next to the model name. Turning the mode on explains once what it means. Stop always works.
- Changing the mode applies from the next tool call.

Allowed commands are matched exactly. Rules such as "anything starting with `git`" are left out on purpose: `git -c` can run any program, and so can many others.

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

The provider reports how many tokens it read. Above 80% of a known limit, the thread shows a warning and offers **Continue in a new thread**, which asks the model for a summary and starts a thread with it. Nothing is trimmed quietly, because that would change earlier history.

## Milestones

**0. Shared parts first.** Lead only.

- [ ] Everything under [change now](#change-now), if it isn't done yet.
- [ ] The tool types, `Tools` and the new commands in `protocol`.
- [ ] In `testkit`: pretend tools, and a scripted provider that makes tool calls.
- [ ] Prove that a command and everything it started can be stopped. Blood's own way [left some processes running](../reference/experiments.md#files-and-commands).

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

- [ ] Real server, real tools and scripted provider: whole replies, Stop, kill and restart.
- [ ] Ten threads, some in one folder. The size, memory and 200-call tests.

**3. Review**

- [ ] A reviewer who didn't write it tries to break the permissions and the folder limit.
- [ ] Real providers, with a low spending limit and a copy of a project.

## Risks

| Risk | Plan |
|---|---|
| A command leaves processes behind | Milestone 0. Check the group again after stopping it. A program that starts its own session still escapes, so say so |
| A bug in a tool stops the server and all replies | Lookups that can't trap, and hostile tests. If needed, run tools in a second process. The `Tools` service allows that without other changes |
| Provider details we only read about | Test each with a real account early, starting with reasoning during tool calls |
| Too many questions, so people stop reading them | Reads are free, and edits can be allowed per thread. Count questions in our own use |
| Custom and Ollama models handle tools badly | A per-model switch to turn tools off. Such a model gets earlier calls as plain text |
| The new packages make the server bigger | `regex` added 0.7 MB in a test. The server is at 2.6 of 5 MB |

## Decided by the user

On 2026-12-25: tools come before remote servers, every permission is configurable, and one mode never asks. The defaults above are our choice and can be changed in Settings.
