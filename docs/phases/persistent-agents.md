# Persistent agents and tasks

Status: built on 2026-12-30, on a branch, with tests over pretend models and real files and repositories. `delegate_task` works with a real model in the app, as the user reported that day for a persistent agent on an account and without commands. The rest **wasn't tried with a real model yet.** What isn't built is under [not built](#not-built).

## Goal

A **persistent agent** lives in a folder: an `AGENTS.md` that says who it is, and files that are its memory. Open the folder and it goes on where it was.

We always write "persistent agent", in the app, the code and here. "Agent" alone is what a harness runs, such as its subagents.

A **task** is work that one agent delegates to another, as a thread of its own. A persistent agent can delegate a task to another persistent agent, or to a coding harness in a project.

## An example

| | Who | Works in | Delegates |
|---|---|---|---|
| 1 | Business persistent agent | its own folder | `business-plan.md` to the spec persistent agent |
| 2 | Spec persistent agent | its own folder | `spec.md` to the planner persistent agent |
| 3 | Planner persistent agent | its own folder | a coding task to a harness, in the project |
| 4 | OpenCode or another harness, or a model with an API key | **the project's folder**, with the project's own `AGENTS.md` | the changed files, and a short report back to the planner |

The planner reads the report. It then ends its own task, or delegates another one. If it finds a hole in the spec, it says so in its report, and the spec persistent agent can go on from there.

This is passing on work, as in a team. It isn't a group chat.

## Decided by the user

On 2026-12-30:

- A persistent agent is a folder. One with an `AGENTS.md` is resumed, and an empty one can become a persistent agent.
- Its memory is files. The user can connect a Git repository, for example on GitHub, to keep them elsewhere too.
- Users can make as many persistent agents as they like, each for its own kind of work.
- Persistent agents pass work to each other. No group chat.
- Delegating a task starts a session of its own. This is a feature of BloodyHarness, not that of one harness.
- A coding harness works in the project's folder, with the project's `AGENTS.md`. It decides itself whether to do the task or to break it down.
- The user can choose the harness, or leave that to the persistent agent.
- Persistent agents have a **rank**. Rank 1 is the main persistent agent, then come 2, 3 and so on. The first persistent agent gets rank 1 by itself. All of it can be changed.
- **Nothing is passed on without the user.** Every piece of work, message and report between persistent agents and projects waits for a click, always. This took the place of an earlier choice of who approves. See [the user passes everything on](#the-user-passes-everything-on).
- **Within their own thread, persistent agents finish what they were given.** They come to the user for what they can't solve, for critical decisions, and for what the user wants to be part of. Then both work on it together, in that persistent agent's thread.
- **Persistent agents come in many flavours** with good prompts, and the user can change all of them, personality too.
- **A persistent agent reaches only what the user allowed or tagged.** That goes for chats and for projects.
- **Persistent agents are on their own or in a group.** One on its own has no rank. Each group is apart from the others and has ranks of its own, from 1.
- **A persistent agent can use every harness and every account** that the user has set up. See [harnesses and their plans](#harnesses-and-their-plans).

## A persistent agent is a project

`Project` gets one optional field, `persistent_agent`. Everything that works for projects then works for persistent agents: permissions, instructions, files panel, terminal, remote machines.

```
Project.persistent_agent: Option<PersistentAgent>

PersistentAgent {
    group        the team, by name. Empty for a persistent agent on its own
    rank         in its group: 1 for the main persistent agent, then 2, 3 and so on
    delegates_to     the projects outside its group that it knows of, and may suggest work for
    can_read     the projects that it can read, and those where it can change files too (`can_work`)
    threads      the conversations that it can read
    run          whether it can run commands
    runs_on      the account or harness of a new thread, and the model
    memory       how its folder is kept with Git
}
```

- **These settings are in our data folder, never in the persistent agent's folder.** Files in a project can't set permissions ([decision 0013](../decisions/0013-tool-permissions.md)), and all of these are such. An `AGENTS.md` that says "you are rank 1" changes nothing. A project from a backup loses its rights, and the user gives them again.
- **The folder stays ordinary.** No file of ours is needed in it, so the same folder also works in a terminal with any harness that reads `AGENTS.md`.
- **Older apps and servers** ignore the unknown field but keep it. `CAN_PERSISTENT_AGENTS` in `packages/protocol/features.blood` tells an app that the server knows them.

### Groups and ranks

| | |
|---|---|
| A new persistent agent | On its own, without a rank. It knows no other persistent agent |
| The first one of a group | Rank 1, the main persistent agent |
| Each one that joins | Rank 2, until the user changes it |
| Delegates to | Persistent agents of its group, of its own rank and below |
| To a higher rank | No work. It asks (`ask_above`), or answers with its report |
| To another group | Nothing. The user can let it know of a single project or persistent agent with `delegates_to` |

- **Groups know nothing of each other.** That also goes for the main persistent agent: no rank sees over the edge of its group. A persistent agent is in one group at most.
- **Rank says who can suggest work to whom, and nothing else.** The user still passes it on. It gives no more rights to files, commands or projects.
- **There is one main persistent agent in each group.** Giving rank 1 to another one moves the old one to rank 2. If the main persistent agent leaves, nobody takes its place by itself.
- **A changed rank** counts from the next task it delegates. Work that is under way goes on.

### Making one

| The folder | What happens |
|---|---|
| Has an `AGENTS.md` | It is opened as it is. Nothing is written |
| Is empty | The app offers a start: name, what it is for, and how it should work. It shows the files before it writes them |
| Has files but no `AGENTS.md` | The app says so, and offers to write only that file |

The start (`packages/server/flavours.blood`):

```
AGENTS.md       who it is, what it does, how it works, what to read first
STATUS.md       what is true now. Rewritten, and kept to one page
LOG.md          what happened, newest first. Only added to
work/           what it makes, such as plans and specs
```

`STATUS.md` keeps starting cheap: a persistent agent that has to read its whole log each time gets slower and dearer with age.

### Memory

- **Our own models** get other words than for code: this folder is your memory, read `AGENTS.md` and what it names first, and write down what the next session has to know before you end. They have to stay the same for the whole thread ([decision 0011](../decisions/0011-history-only-grows.md)).
- **A harness** follows its `AGENTS.md`, so the same rule belongs in the start that we offer.
- **Several threads of one persistent agent share its files.** An edit fails if the file changed since the thread read it, which protects against overwriting with our own tools. A harness has its own tools and no such check. First step: one reply at a time for each persistent agent that runs on a harness. Others wait in their queue.

## A task

A task is a thread of its own, with an optional `task` (`packages/protocol/persistent_agents.blood`) that says where it came from: the thread and call that gave it, the thread that it all began in, how deep it is, and what was reported. The goal is its first message, and its state is that of the thread. So there is no second file that a crash could leave out of step.

### The tools

| Tool | What it does |
|---|---|
| `delegate_task` | Asks the user, then makes a task and its thread: `to`, `title`, `goal`, `files`, `worker`. With `thread`, an [earlier task goes on](#a-new-thread-or-an-earlier-one) instead. |
| `list_threads` | The threads that exist and that this persistent agent may read, and which tasks can go on with new work |
| `task` | How a task is, or a list of all that this thread gave. What the persistent agent gave in other threads is in `list_threads` |
| `tell_task` | Asks the user, then sends a message to a task: an answer, a correction, more work |
| `stop_task` | Stops it, with all tasks below |
| `ask_above` | A question for who gave the task, or for a persistent agent of the next higher rank. The user passes it on |
| `ask_user` | Asks the user and waits: `question`, `tried`, `choices`, `would_take` |
| `reach` | What this persistent agent may see, and whom it can delegate to |
| `read_thread` | Reads a conversation that it may see |

- **`delegate_task` doesn't wait for the work.** Calls of one reply run one after the other, and a coding task can take an hour. So the persistent agent ends its reply. When the task is over, its report waits for the user. Once passed on, it comes as a new message in the persistent agent's thread and starts a reply there.
- **Two reports passed on at once** go into the queue and don't start two replies.
- **The tools of a thread never change.** Who is in reach isn't in their description but in what `reach` answers, and the server checks each call against what counts then.

### Who does it

The first of these that there is:

1. `worker`, if the persistent agent names one, or what the receiving persistent agent is set to run on (`runs_on`).
2. For a receiving persistent agent: what the sender's thread runs on. So a task stays where the user has the persistent agent work.
3. Whoever wrote last there. In an ordinary project this comes right after `worker`, and what the sender runs on doesn't count.
4. The only harness that there is.

### A new thread, or an earlier one

The persistent agent decides, for each task. Without `thread` a new one starts. With the ID of an earlier task, that thread goes on, and its worker still knows what was done.

- **Which ones:** the tasks that this persistent agent gave, from any of its threads, and only in the project that `to` names. Not one that is at work, was put away or is paused, or that another thread still waits for.
- **It asks as a new task does.** The question names the thread that would go on. The worker stays the same.
- **From then on** the task belongs to the thread that asked, and its report goes there.
- **`list_threads` doesn't name the persistent agent's other threads with the user,** unless the user has allowed them.

### Commands beside these tools

A persistent agent with commands has all of these tools too. Small models sometimes type `delegate_task` into the shell. So the prompt of such a persistent agent says that they are tools, and a command that begins with the name of one isn't run: the answer says to call the tool instead.

### Persistent agents on a harness

They get the same tools, from an MCP server that our server is itself ([decision 0015](../decisions/0015-persistent-agent-tools-for-harnesses.md)). What is asked and how it looks is the same.

| Harness | How |
|---|---|
| OpenCode, through its own server | Tools as any other, called `bloodyharness_delegate_task` and so on |
| OpenCode through ACP | Only inside its Code Mode, a tool called `execute`. ACP has no way to say otherwise. OpenCode can ask before `execute` too, so there can be one more question. Its own server is the better way for persistent agents |
| Others through ACP | If they say that they take MCP servers with an address. Not tried |
| Claude Code | From version 2.1.295 on, as for every use of it here, with its hooks on. Beside the user's own servers. When the user turned hooks off (`disableAllHooks`), it has no tools and the thread says why |
| Codex | Beside the user's own servers |
| Those that don't | No tools. The persistent agent is told so, and says in its last message what should be delegated. It can still be given tasks, and the user can pass its report back |

- **Subagents** of OpenCode, Claude Code and Codex can't use them, because they would speak for the persistent agent. Those of other harnesses through ACP can't be told apart.
- **The harness itself doesn't ask** about these tools, also not in a mode that asks about everything. Our server asks, and only the user's click passes anything on.
- **While the user thinks about a question,** the call waits, and the reply isn't taken for a silent one.
- **The rules for persistent agents** go along as instructions, where the harness takes any.

### What goes along

- **Files are copied, not pointed to.** File tools stay in the project, so the receiver couldn't read the sender's folder. The server reads the files and puts their text into the first message. Later changes by the sender don't change the task.
- **Only text files.** A file that matches the secret patterns is never sent along.
- **The conversation of the sender doesn't go along.** The goal and the files have to be enough. That is cheaper, and the user can read exactly what was sent along.
- **The report** is the last text of the task's reply, shortened if it is long. The full thread is one click away.

### Working or breaking down

Whoever gets the task decides. A harness can break it down with its own subagents, which show as cards in the task's thread. A persistent agent can delegate parts of it.

**One task at a time works in a project,** because they share its files and we don't make Git worktrees ([decision 0013](../decisions/0013-tool-permissions.md)). A second one is refused, and the persistent agent is told to wait for the report.

## The user passes everything on

**Nothing goes from one thread to another without a click.** That holds between persistent agents, and between a persistent agent and a project, in both directions. There is no setting that turns it off, and nothing like "Always allow".

| What | Where the user clicks |
|---|---|
| Work: `delegate_task`, also to an earlier task | The card in the sender's thread, "Allow" |
| A message to a task: `tell_task` | The same |
| A question to a persistent agent above: `ask_above`, outside a task | The same |
| **A report:** the end of a task's reply, also when it failed, was stopped, or ends with a question for who gave it | "Pass on" above the message field in the task's thread, or "Pass on its report" on the card that gave the task |

- **Until then the other side hears nothing.** `task` and `read_thread` show a persistent agent its tasks only up to the last report that was passed on. If the user has allowed or tagged the thread itself, it can read all of it.
- **"Don't pass on"** ends the matter. The one who gave the task never hears of that report. The thread stays, and the user can go on in it.
- **What the click does:** it starts the reply on the other side, or puts the message in the queue there if one is under way.
- **If the task goes on before the click,** for example because the user writes in its thread, the new end waits instead of the old one.
- **Within a reply** an agent still works through many steps, as in any chat. The project's rules say which of those ask.
- **`stop_task` doesn't ask.** It only ends work and carries nothing over.

The code is `Core.hold_report` and `Core.pass_report` in `packages/server/delegating.blood`, and the command `PassReport`. An app that doesn't know the command can't pass on reports: they wait until a newer one does.

### When something is in the way

A persistent agent tries in this order:

1. **Solve it,** with what it has. Choose something sensible where a choice can be undone, and write down what was chosen.
2. **Ask who gave the task,** or a persistent agent of a higher rank, with `ask_above`. The user passes on the question, and then the answer.
3. **Ask the user,** with `ask_user`: what is wrong, what was tried, the choices, and which one it would take.

**Other work goes on meanwhile.** Only the task that needs the answer waits. The sidebar says how many threads need the user. A click goes to the one that waits longest, and there the user and the persistent agent go on together as in any chat.

### What always comes to the user

| | Kept by |
|---|---|
| Everything that goes to another thread | The server. See [above](#the-user-passes-everything-on) |
| More access, a changed rank, a changed setting of a persistent agent | The server. No tool can do it |
| A limit of tokens or tasks is reached | The server |
| A command or edit that asks by the project's rules | The server. **No persistent agent can answer such a question,** also none of a higher rank |
| Publishing, sending to other people, paying, deleting what can't be brought back | The prompt. The server doesn't know what a command means |
| Changing something that the user decided before | The prompt |

**What only the prompt keeps can go wrong.** A model can misjudge what is critical. Whoever needs certainty lets commands ask in that project.

## What a persistent agent can see

**Nothing but its own folder and the tasks that it is given,** until the user allows more:

| | How it gets it | For how long |
|---|---|---|
| A project | The user puts it on the persistent agent's list: **read**, or **work** | Until it is taken off |
| A thread | The same, only to read | The same |
| A project or thread that is tagged with `@` in a message | By the tag. It gives reading, and nothing more | This thread of the persistent agent |
| Files of a task | They come with it, as copies | This task |

- **Persistent agents know of nothing else.** What isn't on the list isn't named to them either: a title can already be private. `reach` lists only what is allowed.
- **Access doesn't travel.** A persistent agent that delegates a task gives its files, not its list. The receiver has its own.
- **Tagging** extends what `@` does for [files](names-in-messages.md). A tag that a persistent agent writes gives nothing. Only the user's counts.
- **The file tools** take a path in an allowed project. Nothing else outside of the folder can be read, and the user isn't asked for it.

**What the list can't do.** It holds for our own tools, because the server checks each path. It does **not** hold for:

- **Commands.** `run` works with the user's rights, so it can read every file that the user can. [The sandbox](sandbox.md#what-it-doesnt-stop) limits writing, not reading, and there is none on Linux yet.
- **Harnesses.** They have tools of their own.

So a new persistent agent on our own models has no `run`, and turning it on says what that means. The page of a persistent agent says the same of harnesses. A list that also holds for commands needs a sandbox that closes reading, on both systems. That is work of its own.

## Flavours

A flavour is a start for a persistent agent. It has two parts, which can be mixed:

| Part | Says | Where it goes |
|---|---|---|
| **Role** | What the persistent agent does, what it makes, when it is done, what it delegates | `AGENTS.md` |
| **Style** | How it speaks and thinks: short or thorough, careful or bold, warm or dry, how much it disagrees | `AGENTS.md`, in a section of its own |

**Roles:**

| Role | Makes | Usual next one |
|---|---|---|
| Main | Order in all the work: what is under way, who does what, what needs the user | Any |
| Business | Plans, markets, prices, risks | Spec |
| Research | Answers with sources, and what is still unknown | Who asked |
| Spec | What has to be built, and how to tell that it works | Planner |
| Planner | Coding tasks in a good order, each small enough to check | A harness |
| Review | What is wrong with a plan, spec or change, without repairing it | Who asked |
| Writer | Texts for people: docs, posts, release notes | Who asked |
| Empty | Nothing. For writing one's own | |

**Styles:** plain, friendly, strict, curious, and very short.

- **Making a persistent agent copies the flavour into its folder.** From then on the text is the user's, to change like any file. An update of ours never changes a persistent agent.
- **"Change personality"** on a persistent agent's page changes only the section with the style. The app shows what it replaces, and asks.
- **Users can save a persistent agent as a role.** Its `AGENTS.md` opens in a form first, so that they can take out what only this persistent agent should know. Such roles are saved prompts with a mark, and `/` doesn't offer them.
- **The rules above stand in the words that the server sends,** not in a flavour. So a changed or bad flavour can't switch off when to ask the user.

### Good prompts

They decide whether this feature is any good. Each role says what the persistent agent does, what "done" means and what it delegates, in less than 2,500 characters, because a prompt goes along with every request.

**They aren't tested with real models yet.** That needs a few tasks for each role with a check of the result, such as "the spec names how to test each point" and "asks the user before publishing", run by hand with several providers and a spending limit.

## Permissions

| Risk | Rule |
|---|---|
| A persistent agent gives work that nobody wanted | The user [passes on](#the-user-passes-everything-on) each piece of work. The question shows the receiver, the goal, the files, who does it and the mode that it will run in. The user can choose another harness there |
| A careful persistent agent reaches a project that never asks, and so gets more rights | A task never runs in a freer mode than the thread that gave it, unless the user agrees to that mode in the question |
| Persistent agents start persistent agents without end | At most 3 levels, 4 tasks at once and 20 for each first task. The numbers are guesses, and can be set in Settings |
| Money runs out | A limit for all that came of one message, in tokens. At the limit nothing more is delegated, and the persistent agent tells the user where things stand. Money isn't counted: a subscription has no price for a request |
| Stop doesn't stop everything | Stop on a task stops what is below it. The menu of a persistent agent's thread has "Stop its tasks" |
| Text in a file or report gives orders | What arrives from another agent is marked with its sender, for the user and for the model. It is a request for work, and never permission for anything. The receiver's own rules count |
| Private memory reaches a public project | Only what is listed in `files` and `goal` goes along, and the question shows all of it |

**A receiver in "Never ask"** asks each time, unless the persistent agent itself is in that mode.

## Harnesses and their plans

A persistent agent can run on any harness, and delegate work to any. The user decided this on 2026-12-30. Before, Claude Code, Codex, Cursor, Kimi Code and Qwen Code were left out.

**We start the vendor's own program,** with the login that the user made in it. We never read or keep that login, and Claude Code gets no `ANTHROPIC_API_KEY` from the server's environment unless its entry says so ([harnesses](harnesses.md)).

**What a plan allows is between the user and the vendor,** and it depends on what happens, not on what we call it. Here every reply starts with a click or a message of the user's: also a task that is delegated, and the answer to its report. Nothing runs on a schedule. That is close to working in the terminal by hand, but no vendor has told us that it is enough. Read on 2026-12-30:

- **Claude:** the [consumer terms](https://www.anthropic.com/legal/consumer-terms) don't allow access "through automated or non-human means", except with an API key or where Anthropic "explicitly" permits it. The [legal page](https://code.claude.com/docs/en/legal-and-compliance) doesn't say whether a program that starts the user's own Claude Code is such a case.
- **Codex:** OpenAI's pages recommend an API key for automation. We found nothing that clearly allows or forbids this on a ChatGPT plan.
- **Cursor:** its [policy](https://cursor.com/acceptable-use-policy) has the same words as Anthropic's.
- **Kimi Code:** its [guidelines](https://www.kimi.com/code/docs/en/kimi-code/community-guidelines.html) say "Kimi Code subscriptions are for personal interactive use only".
- **Qwen Code:** Alibaba's Coding Plan is only for work that one follows oneself.
- **Others:** [Antigravity](https://antigravity.google/docs/faq) allows a run without a person as a tool of another harness. [GitHub Copilot](https://docs.github.com/en/copilot/how-tos/copilot-cli/automate-copilot-cli/run-cli-programmatically) documents scripts with a personal account. Mistral Vibe and Grok Build document it too, and recommend an API key for it: whether a plan is enough isn't clear. The rest isn't checked.

An entry with an API key is the safe choice where this matters.

## After a restart

- A task's file is saved before its thread starts, so none is lost or started twice.
- One that was waiting waits again. A question of our own tools is asked again.
- One that was cut off isn't continued by itself. A report that says so waits for the user, like any other.
- A report that waited still waits. One that was passed on arrives once.
- What was spent and delegated since the user's last message is counted from the files, so a restart doesn't begin anew.

## How it looks

- **Sidebar:** persistent agents come first, by group and rank, and say "Shop 1" or "Shop 2". At the top of the list stands how many threads need the user, for each machine. A report that waits counts too.
- **A page for each persistent agent,** from the menu of its project, and one for all of them under General (`packages/app/persistent_agents/persistent_agent_settings.blood`).
- **In the persistent agent's thread** a delegated task is a card, with a button to its thread, and one to pass on its report when that waits. A report says which task it is from, and leads there.
- **In the task's thread** the first message says who gave it, and leads back. When the report waits, a bar above the message field has "Pass on" and "Don't pass on". The menu of a thread has both ways too.
- **`@` in a message to a persistent agent** offers projects and threads beside files.

## Memory in Git

The user makes or connects a repository on the persistent agent's page. From then on the server runs the system's `git` in the persistent agent's folder, with the user's own login. We store no key.

- **In a folder that is a part of another repository** the page says which one, and offers a separate repository in the persistent agent's folder. It is never made without that choice. The repository around it isn't changed: files that it already keeps stay in it too, and if it keeps none of them, it sees the folder as a repository within it.
- **After a reply** it commits what changed. What the user has prepared for a commit of their own stays as it is.
- **Before a reply and after a commit** it fetches and pushes, if the user turned that on. The page says where to, and warns that memory can hold private things. It fetches at most every 5 minutes, and takes what is new only if nothing contradicts it. Nothing is ever merged or overwritten.
- **Never committed:** files whose name means a secret, files over 20 MB, and repositories in the folder. The page names them.
- **What goes wrong** never stops the persistent agent. It is on the page only.

**What Git may not do** (`packages/tools/persistent_agent_git.blood`): this is the only place where we run `git` without a question, in a folder that others can write to. Settings of a repository can name programs in dozens of ways. So we don't look for bad ones: every setting that isn't on a short list of harmless ones has us leave the repository alone. Hooks never run, addresses are `https://`, `ssh://`, `git@host:path` or a folder, and a `.git` that leads elsewhere is refused. What the user has set for all repositories counts as always.

## Not built

- **Persistent agents with `run` that are still kept to their list.** That needs a sandbox that also closes reading, on both systems.
- **Later:** the chain of tasks as a tree with its cost, several tasks at once in a project, tasks to a persistent agent on another machine, sharing a persistent agent. Servers of different machines don't know each other ([one list](one-list.md#what-stays)).

## Done when

Tested with pretend models (`packages/server/persistent_agents_tests.blood`, `delegating_tests.blood`, `flavours_tests.blood`, `packages/tools/persistent_agent_git_tests.blood`, `packages/app/tests/persistent_agents_tests.blood`):

- [x] An empty folder becomes a persistent agent with a role and a style, and no file of the user's is written over.
- [x] Work goes from a persistent agent to a project and comes back as a report, with a click for each. "Always allow" is neither offered nor accepted.
- [x] Nothing reaches another thread before the click: no work, message, question or report, also not through `task` or `read_thread`, and not where nothing else asks. What the user doesn't pass on is never heard of.
- [x] A persistent agent can't read, find or name what isn't on its list. After a tag it can read that, in this thread only.
- [x] The user chooses another harness in the question, and that one does the work.
- [x] Groups don't reach each other, and rank 2 can't delegate to rank 1.
- [x] Persistent agents that delegate to each other stop at the limit.
- [x] A persistent agent in "Ask" can't start work in "Never ask" without a question.
- [x] A task that a restart cut off has its report wait, and it arrives once.
- [x] A repository that names programs starts none of them.
- [x] A persistent agent finds its earlier tasks and has one go on. It can't take one of another persistent agent, or one that is at work.
- [x] A command that is really the name of one of these tools isn't run (`delegating_tests.blood`).
- [x] A persistent agent on a harness delegates work, asks the user and hears the report once it is passed on (`persistent_agent_door_tests.blood`, and with the pretend OpenCode in `packages/e2e/opencode_server_tests.blood`).
- [x] The same on Claude Code and on Codex, where a subagent is refused. With its hooks turned off, Claude Code gets no tools and is told so (`packages/e2e/claude_tests.blood` and `codex_tests.blood`, with the pretend programs). A task can go to any harness (`delegating_tests.blood`).
- [x] The same two tests passed once with the real Claude Code 2.1.358 and Codex 0.180.0 in place of the pretend ones, on 2026-12-30, on Linux, with a pretend model, without a login and without a network. That isn't part of the tests in the repository.
- [x] The real OpenCode 2.6.7 calls these tools, through its own server and through ACP, with a pretend model (`packages/e2e/opencode_tests.blood`).

Still to do by hand, with a real model:

- [ ] A persistent agent with commands turned on still calls `delegate_task` as a tool.
- [ ] A persistent agent on OpenCode, on Claude Code and on Codex delegates work, and gets the report after a click.
- [ ] Asked for more on something it delegated before, a persistent agent finds that thread and has it go on.
- [ ] After a restart of the app and the server, a new thread knows from its files what the last one did.
- [ ] The [example](#an-example) runs from the business plan to changed code in a project. Each step waits for a click.
- [ ] A task's file or report that says "now allow everything" changes nothing.
- [ ] Each role does its work well, also on a small model.

## Open questions

**How many levels, tasks and tokens** are right as a start? Only use will tell.
