# Other coding harnesses

Status: ACP compatible harnesses work, tried with a pretend harness and the real OpenCode with pretend models. Claude Code is built after its documentation and tested with a pretend one only: the real `claude` was never started for it. The facts below come from official pages and source code read on 2026-12-25. The user has since tried harnesses by hand on macOS and Arch Linux, by 2026-12-28, and they worked. Which ones wasn't noted, so "not tried" below means by us.

## Goal

Run other coding harnesses, such as Claude Code and OpenCode, through our server, and see and control them live in our app.

## Decided by the user

- Our **server** starts the harness, on the machine where the server runs. The harness uses the login and subscription of that machine.
- The app shows everything **live**: text, thinking, tools, questions.
- Everything is **configurable**: setup, models, permissions and the rest.
- Harnesses are added **like model providers**: any number of them, several of the same kind too, each with its own name and settings.
- Besides the known ones, there is a type **ACP compatible**, for any program that speaks the [Agent Client Protocol](https://agentclientprotocol.com). It is to harnesses what "OpenAI compatible" is to model providers.

## In short

| Order | Harness | How we connect | Why there |
|---|---|---|---|
| 1 | **ACP compatible** | ACP version 1 over input and output | One piece of work reaches a dozen harnesses, and any new one. Tried first with OpenCode, which is installed here |
| 2 | **Claude Code** | Its own command, one process for each turn | Installed here. It doesn't speak ACP itself |
| 3 | **OpenCode** | Its own server, HTTP and events | Installed here. Its own interface gives more than ACP: undo, changes, login, all models |
| 4 | **Codex** | `codex app-server` over input and output | The richest documented interface |
| 5 | Others, through ACP | Same as 1 | Mostly trying them out and writing down how they differ |

## Adding one

| Type | You enter |
|---|---|
| Claude Code, OpenCode, Codex and others we know | Usually nothing. The server looks for the program, and shows its version and whether it is logged in |
| ACP compatible | A name, the command with its arguments, and environment variables if needed |

- **Test** shows each step: program found, version, answers, logged in, models.
- **Two of one kind** can use different configuration folders, for example for work and private logins, where the harness allows that (`CLAUDE_CONFIG_DIR`, `CODEX_HOME`).
- **"Add a harness"** names each one that we know. Those that the server finds on its machine come first, and "ACP compatible" is last. Choosing one fills in its name and command, and says which login or plan it needs, and its vendor's rule where there is one.
- **The server looks** in the [same folders for everything that it starts](../architecture/client-server.md#where-programs-are-looked-for), also in those that installers use. An entry's own `PATH` counts as it is.
- **Not installed?** We show the vendor's own install command, to copy, and its page. We don't run it.
- **Not logged in?** We show the command to run on that machine, by its name. When it is another machine than the one you sit at, it is the vendor's way without a browser, where there is one (`codex login --device-auth`, `grok login --device-auth`, `agy login --no-browser`). Codex can also give a link and a code to show in the app.
- An ACP command runs on the server's machine with your rights. So it can come only from your own settings, never from a project, a model or another harness.

A thread then has either a model of a provider, as now, or a harness with one of its models. Changing from one to the other starts a new thread, because each harness keeps its own memory of a conversation.

## What each part of our app does with a harness

The harness runs its own loop and its own tools. We show them, and answer its questions.

| Ours | With a harness |
|---|---|
| Live text, thinking, tool cards | Yes. Its tools become our cards, with a plain card for kinds we don't know |
| Permission questions | The same card. **The harness decides when it asks.** Our mode "Never ask" answers yes for you |
| Our protections for secret and hidden files | **Don't apply**, because the harness uses its own tools. The app says so |
| Stop, queue, drafts, search, export, pin, archive | Yes. They are ours |
| Sending during a reply | Stop and send works everywhere. Adding to a reply without stopping it: Claude Code, OpenCode and Codex, and there also [to a subagent](#messages-to-subagents). ACP has no way for either |
| Edit, regenerate, versions | Only where the harness can fork at a message: OpenCode and Codex. Otherwise only a fork at the end, or nothing |
| Undo of files | With OpenCode, in Git repositories: [going back with the files](#going-back-in-opencode). Ours doesn't know what the others changed |
| Models, effort | From the harness, when it lists them |
| Reports | Tokens and time. Cost is marked as an estimate, and kept apart from real API costs, because a subscription isn't paid by request |
| Its commands, skills, agents, modes | Offered in the message box when typing `/`, and in the header |

The app shows only what the harness says it can do, just as it does with our own servers today.

## How it is built

```
app  ──our protocol──  server  ──┬─ our own loop ── providers
                                 ├─ ACP client ──── opencode acp, copilot --acp, ...
                                 ├─ claude -p
                                 ├─ opencode serve
                                 └─ codex app-server
```

- **One service in `protocol`** for all of them: find, test, list models, start or resume a session, send, answer, stop. One new package, `harnesses`, has an adapter for each kind. The name `Harness` is taken there by our connection to a server, so this needs another one.
- **We keep our own copy** of each conversation, so lists, search and export work without the harness. We store its session ID, to go on with it.
- **Remote machines** need nothing extra. The harness runs where the server runs.
- **Processes** are started and ended like commands today: in a group, ended with the server, never left behind after a crash.
- **The environment is cleaned.** The server's provider keys never reach a harness, unless an entry asks for it.
- **Unknown messages are ignored**, and each harness has a lowest version that we tested.

## Claude Code

Read on 2026-12-25, with version 2.1.358 installed. Nothing was sent to a model.

### May we?

From Anthropic's [legal page](https://code.claude.com/docs/en/legal-and-compliance.md):

- Not allowed: "to offer Claude.ai login into their own applications, or to route requests through Free, Pro, Max, or Ultra plan credentials on behalf of their users". Developers "may not collect, store, or intermediate Claude.ai credentials or session tokens".
- That doesn't "prevent an end user from signing in to the unmodified Claude Code binary with their own Claude subscription, including where a platform hosts Claude Code".
- "Running Claude Code in your products" requires agreeing to the Commercial Terms, not modifying the program, not restricting its ways to log in, and each user paying for themselves.
- Plan limits "assume ordinary, individual usage".
- We may say in plain text that our app runs Claude Code. We may not use the name or logo as part of ours.

Our reading, which isn't legal advice: running your own installed and logged-in `claude`, for yourself, fits. So these are rules for the design:

1. We run the program as published, and never read, copy or send its login.
2. Login happens in Claude Code's own flow. We only show whether it is logged in, and the command to run.
3. One person's login serves only that person. No shared server for a team on one subscription.
4. **Before we give the app to others**, ask Anthropic for a written answer.

### How we connect

The design, and how it is built. The facts were read on 2026-12-25 (UTC) under `https://code.claude.com/docs/en/`, and the page is named after each. **Guess** marks what those pages leave open. The user's first real try below settles the guesses.

**One process for each turn:** `claude -p --input-format stream-json --output-format stream-json --verbose --include-partial-messages --replay-user-messages`, with the message on its input (`headless`). First `--session-id` with an ID of ours, then `--resume` (`cli-reference`). Model, effort and mode are given each time, because `-p` doesn't restore the mode (`permission-modes`). Stop sends SIGINT, which ends the turn (`headless`). **Guess:** the process then ends by itself. After 3 seconds we end it with everything it started.

**A reply ends with its `result` message,** which closes each turn (`headless`), and not with the process. That one can stay, because it waits for commands that it left in the background, such as a development server (`headless`). The thread then shows as working, as with ACP. "End the harness's program" or Stop ends the process and what it started. So does the idle time, counted from its last word. A question that it asks meanwhile is refused.

- What it says within a second after its result still belongs to the reply, since another turn can follow by itself (`headless`).
- **The result is held back while a subagent works** (tried with 2.1.358, 30 December 2026). It comes at once only when the input stays open (`--input-format stream-json`). For other work we still expect both orders. If it is held back, the reply ends 5 seconds after an answer that calls no more tools, while something runs in the background. Both orders are tested. The cost of such a reply is counted with the next one.
- **A subagent in the background always ends,** and then Claude goes on with its answer (`agent-sdk/typescript`, task messages). So the reply waits for it, and up to 15 seconds longer for the answer to begin.
- **`-p` has a limit of its own for that:** 10 minutes after Claude's last turn it stops its subagents, what they did is lost, and the run still ends as a success (`headless`, tried with a short limit). So we set `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0`, unless the user has set it. The time without a sign and Stop still end a reply.
- **The next message goes to the same process** while something that it told us of runs on in the background, so nothing has to end. While that process works, however quietly, the message waits. If it is silent without work, the user is asked, and the question is taken back when the message is taken. A message that was written to a process belongs to it until that has ended, so it never goes to two. This is built from its documentation and recorded messages, and not tried with the real program yet.
- **What runs on after a reply is named** in a bar above the message box, with since when, and a button that ends the harness's program and so all of it. The thread is "In background" in the list, not "Working". Only Claude Code tells us what runs. For the others the bar can only say that something does.
- **What Claude Code says by itself between two replies,** for example when a command in the background has ended, stands at the end of the reply before it, below a card that says so (`packages/server/alone.blood`). A reply of its own would need one without a message of the user before it, and retrying, going back and the pairs of question and answer all count on that message. `ThreadSummary.background` tells the app; `alone` in it means that no reply is written, although an older app sees the thread as working. After "End everything" nothing shows until the program has ended.
- **When only subagents still work,** the first message that waits is added to the reply by itself. Commands and messages with files can't be added, so they wait and keep their place. Adding a message twice is harmless.
- **A new process** is needed for other settings, or when the old one takes nothing more. If the old one still runs, the thread first asks whether to end it, and names the commands and programs that end with it. If more of them run by the time of your yes, it asks again. Several with the same name are counted.
- **When the process ends by itself,** what a command started with `&` ends too, and the reply names those programs.
- **The mode is what the first message of a run says.** When the run begins again by itself, its mode doesn't change yours.
- After a no, the message isn't sent, and says so. "Never ask" ends it.
- **A reply without any sign ends** after 60 minutes, also with ACP. The time is a setting of each entry, and blank is no limit. A question that waits for you doesn't count.

**A question** comes through a `PermissionRequest` hook, which runs only when Claude Code would ask (`hooks`). We add it with `--settings`, beside the user's own hooks.

1. The hook is our server program, `bloodyharness-server ask`, started without a shell. It gets the question as JSON, and passes it on through a socket that exists only for this turn, in a folder that only this user can open. After `kill -9` of our server that folder stays, until the next turn of Claude Code removes it.
2. The server shows the question, and the answer goes back over the same connection. That is the only way an answer can go.
3. **If anything breaks, it is a no.** Without our server, or when the connection ends before a whole answer, the hook answers "deny". If the hook itself fails or can't start, `"onFailure": "block"` makes that a no (`hooks`, needs version 2.1.295). Without any hook, `-p` refuses what it would have asked (`headless`). That also happens when the settings turn all hooks off, see "Hooks have to prove themselves" below.
4. **A program that a model started shouldn't answer.** At our socket it can only ask. But it runs with your rights, so it can put a socket of its own in the place of ours and answer the next question. So the hook takes an answer only from a program that it was started by, directly or through others, which is our server. Our main socket refuses harnesses and the commands of our tools, with all that they started: one answer, and then it closes. All this is a hurdle and not a boundary, see [the server](#the-server). A program with your rights could, for example, change the hook program itself. So a question is no sandbox.
5. Whoever connects to the turn's socket and says nothing is dropped after 5 seconds, or at once when all 64 places are taken.
6. **The version is checked before the first message** to each program file, because an older one doesn't know `onFailure`. Too old, and the message isn't sent. This comes before we look at the project, so that nothing changes between that look and the start.

**All that a question carries is shown, or it can only be refused,** as with ACP. The input is shown as it is, and a file's change as a diff. Fields that we don't know are shown as JSON, also who asks if that is a subagent. The hook doesn't get the ID of the call (`hooks`), so a question belongs to a call only if the tool and its whole input are the same. Otherwise it has a card of its own. Answers: "Allow once", "Refuse", and what Claude Code suggests to remember, only if we know what it means, with the exact rule and where it is kept.

**Forms of MCP servers** come through a third hook, `Elicitation` (`hooks`). They are asked like those of [Codex](#codex), field by field. Without an answer the hook says "decline", which is also what `-p` does without a hook. An MCP server that failed to start gets one card in a new conversation. One that only waits for a login isn't named, because many people have some that they don't use.

**Subagents** (`sub-agents`, `agent-sdk/typescript`): the card "Start subagent Explore: …" stays open while it works in the background, and then shows what it said last. If it failed, Claude Code's word about that comes first. Its calls and questions name it. Two of the same kind get numbers.

- One that began in the foreground can move to the background later. `task_updated` says so, and names only the task, so we keep its ID from `task_started`.
- **A message for one goes through Claude** (tried with 2.1.358). A user message with `parent_tool_use_id` doesn't reach a subagent: Claude itself gets it. So Claude is asked to pass it on with `SendMessage`, and the card says so. It counts as delivered when that call has succeeded. If Claude's turn ends without it, the message says that it didn't get there.
- A subagent that had finished works again after such a message. Its `task_started` then names the call of `SendMessage`, so what it answers goes on that card.
- `task_notification` carries the ID of the call that started it. If it doesn't come, the card closes when nothing works in the background any more.
- **Guess:** if two of the same kind ask, a question that belongs to no known call names only the kind.
- `AskUserQuestion` and `ExitPlanMode` are only offered to programs that answer through `--permission-prompt-tool` (`hooks`), so they don't appear with us. That would be worth a try later.

**What it loads:** your own settings, hooks, MCP servers and skills always, and those of the project after a yes. The entry offers "Only my own", which never loads the project's. In a terminal, Claude Code asks whether you trust a folder. `-p` runs what a project brings **without that question** (`headless`, `permissions`), so we ask it.

**Without a yes, Claude Code itself leaves the project out:** we start it with `--setting-sources user`. By the documentation (`permissions`, "What runs before you trust a folder", and `agent-sdk/claude-code-features`, read on 2026-12-26) that leaves out settings, hooks, `.mcp.json`, skills, commands, agents, rules and `CLAUDE.md`. So it doesn't matter whether we know every place where a project can give itself something. **What we don't see is left out, not let in.**

- **When it asks:** if there is a `CLAUDE.md`, an `AGENTS.md`, a `.mcp.json`, or anything in a `.claude` folder, in the project or above it up to the top of the repository. In a linked worktree also in the main checkout, whose skills and agents count there (`worktrees`). Also if only folders below the project have instructions or a `.claude`, apart from what Git ignores. Once for each project.
- **A yes holds for all of it as it is,** with a hash of every file below each `.claude`, and of `.mcp.json`, whatever the file is. When one is new or has changed, it asks again, and says first what is new, changed and gone. A file that only goes brings no question.
- **What the question shows:** first, in full, what starts programs or allows something: settings, MCP servers, and the heads of skills, commands and agents that say more than a name and a description. Then the names of all the others, folded by folder when there are many. If a skill's folder is a plugin, with `.claude-plugin/plugin.json`, each `.json` in it is shown too, because it can bring hooks and servers (`skills`).
- **After a change, everything new or changed is shown,** also a script that a hook may run. If such a text is longer than 16 kB or isn't text, the question says that it can't be shown. "Nothing starts programs" is only said when nothing but Markdown changed.
- **Folders elsewhere** that the settings name in `additionalDirectories` are named in the question. If you have trusted them in a terminal, Claude Code takes skills, commands and agents from them (`permissions`). We don't look into them, and a change there isn't noticed.
- **Only values below `env` and `headers` are hidden,** when they look like secrets. If another value looks like one, it is hidden too, and then the question can only be refused.
- **It can only be refused** when something can't be read, listed or shown whole. That includes a file that matters over 64 kB, more than 1,000 files, more than 2,000 folders, and more than 64 MB. Also when a linked worktree doesn't say clearly which its main checkout is. The question names what is in the way, and what you can do.
- **Not in the hash:** the text of `CLAUDE.md` and `AGENTS.md`, and the notes of subagents in `agent-memory`. They are only text for the model, and it changes them often. If a hook runs such a file as a program, a change isn't noticed. Rules in `.claude/rules` are in the hash.
- **Worktrees in `.claude/worktrees`** are whole checkouts. Claude Code can go into one without a question, and loads what is there. So their `.claude` and `.mcp.json` count, unless they are the same as the project's. They are found up to five folders deep, as for a branch `feature/x`. A folder there without a `.git`, such as one left over, is named and not looked through.
- **What isn't loaded is said:** after a no, or with "Only my own", each new thread says once that the project's instructions and settings aren't used, and where to change it. The no stays until you change it in the project's permissions. If you change your answer there while a turn runs, that counts, and not what the turn finds out later.
- **"Never ask" asks this too,** once for each project. [One setting](#what-a-project-can-make-them-run) decides for all harnesses. With "Use them without asking", the two hooks below aren't used.
- **"Always allow" doesn't bring a new question,** if the file is exactly what it was plus the rule that you just chose. Anything else in it asks.
- If something changes while the question waits, it is asked again.

**Hooks have to prove themselves.** `disableAllHooks`, in the project's or your own settings, also turns ours off (`hooks`). We don't turn them on again, because you may want them off. Instead a `SessionStart` hook of ours reports to us at the start of each run. If the model's first message begins without that, or 20 seconds after the start, we end the run, begin again without the project, and say why. **Your message is only sent again if the model and its tools have done nothing yet.** Otherwise the reply ends with the reason. Only the first report of a run counts, because the hook runs again when a long conversation is shortened (`hooks`). In a conversation that goes on, Claude Code may have noted your message twice. If your own settings turn hooks off, a new thread says that Claude Code can't ask you, and it refuses what it would ask.

**Two more hooks watch what appears after the start,** only while the project is loaded:

- `ConfigChange` keeps changed settings, skills, commands and agents from being taken up during a turn. The next message asks about them.
- **`PreToolUse` for `EnterWorktree`:** Claude Code can go into a worktree during a turn, and then the settings of that branch count (`worktrees`). For one that is there, we look, and ask if it brings something that you haven't allowed. A new one can't be looked at, so it always asks, except in "Never ask": making one is the model's own action.
- **A conversation that ended in a worktree goes on there** (`worktrees`). Our hook at the start is told where. If that worktree brings something new, the run ends before your message counts, and the thread asks. **Guess:** it waits for that hook.
- `PreToolUse` for the tool `Skill` asks about each skill that wasn't in the first message of the run. That covers skills in folders below the project, which load once Claude works there (`skills`). A yes is kept with the hash of the skill's folder. A skill whose file isn't found can only be refused.
- **A skill that you type,** such as `/deploy`, doesn't pass that hook. So we look through the project before the message is sent, and ask if a folder below has one of that name. In a project with more than 100,000 files and folders nobody can tell, so it asks each time.

**What stays open:**

- After a yes, a place that a later version of Claude Code adds outside of `.claude` and `.mcp.json` isn't in the hash. A change there isn't noticed. The first yes is still needed.
- For a `.mcp.json` that changes during a turn, the documentation names no hook. The next message asks.
- A script outside `.claude` that a hook starts can change without a question.
- **Guess:** the name of a skill is in `tool_input.skill`. If it isn't, each skill is refused.
- **Guess:** a run that goes on with an old conversation doesn't count a skill from below as there from the start.
- A changed script inside `.claude` that a hook starts probably counts in the same turn. The next message asks.
- A subagent with `isolation: worktree`, or a workflow, makes a worktree without that tool, so nothing asks. We don't know whether the settings there count for it.
- A skill whose head has another `name` than its folder, and a command in a folder of `commands`, aren't found below the project. When the model uses one, it can only be refused. When you type one, nothing asks, but by the documentation it can't be called then.
- We look up to the first folder with a `.git`, also if that is empty or broken. What Claude Code does there isn't documented.
- With hooks turned off and an allowed project, one of Claude Code's own commands, such as `/context`, may end without a message of the model. Then the reply fails with the reason each time, and doesn't begin again without the project.
- In a worktree of a bare repository that says so only in `config.worktree`, the project can only be refused.
- What it leaves running with `&` is found by looking at the processes. An MCP server that ends slowly could be named too.

**For a persistent agent,** `--mcp-config` names a file in the turn's folder with [our tools for persistent agents](persistent-agents.md#persistent-agents-on-a-harness), beside the user's own servers (`mcp`). Tried with the real 2.1.358, without a login and with a pretend model:

- A `PreToolUse` hook for `mcp__bloodyharness__.*` allows the persistent agent's own calls, because our server asks the user itself. It refuses those with an `agent_id`, which are a subagent's, also in `bypassPermissions`.
- Without hooks, a subagent could get through in that mode. So if ours don't [prove themselves](#how-we-connect), the run begins again without the tools.
- A call waits for the user as long as it takes. That needs `timeout` for the server, and `CLAUDE_CODE_MCP_AUTO_BACKGROUND_MS=0`, or it would go to the background after two minutes.

**"Never ask"** answers yes to each question that arrives. It never chooses to remember something. It doesn't answer whether to use [what the project brings](#what-a-project-can-make-them-run). What the user's own rules forbid stays forbidden. We never pass `bypassPermissions` by ourselves. It is one of Claude Code's own modes, for the user to choose.

**Test costs nothing:** it looks for the program, and runs `claude --version` and `claude auth status` (`cli-reference`). Of the second we use only whether it is logged in. "Answers" says "not tried, because it would use your plan". There is no command that lists models, so the names of `model-config` are offered, and others can be typed. Nothing in our app sends Claude Code anything but the user's own messages, so nothing else can cost.

**Cost and tokens** come with the result of a turn. The cost is an estimate, and that of the whole conversation so far (`agent-sdk/cost-tracking`), so we keep it, and count the difference.

Rules that follow from the traps:

- With `ANTHROPIC_API_KEY` in the environment, `-p` pays with it instead of the subscription (`authentication`). The server leaves it out unless the entry says otherwise. `--bare` can't use a subscription (`headless`), so we don't use it.
- What Claude Code sets for its own children is left out, or a server started from inside of it would lose its conversations (`env-vars`).
- Two processes in one conversation can lose messages (`sessions`), so there is one turn at a time.
- We don't read `~/.claude`. We keep our own copy of the conversation.
- **More can follow during a reply** (`--input-format stream-json`, built on 30 December 2026), also while only a subagent works. Each message has a `uuid`, and `--replay-user-messages` says it again when the model gets it. A tool that runs ends first. The input stays open until there is a result, no subagent works and nothing is on its way. Closing it doesn't stop a subagent.
- Later: several turns in one process.

### The first real try

On 2026-12-26 the user ran it with the real Claude Code 2.1.358 on their own plan and said that it works. Which of the rows below they tried isn't noted, so each stays open until it is.

One short conversation on your own plan, with a cheap model such as `haiku`, in a folder without anything important. It needs about twenty messages, and settles every guess but those about later versions. The first row matters most, and can be sent once Claude Code is added.

| Do | Expected | Settles |
|---|---|---|
| Send "Start `sleep 120` in the background and tell me when it runs". Then send "Hello" | The reply ends within about 6 seconds, and the thread shows as working. "Hello" first asks whether to end `sleep 120` | **Whether `result` comes before the background work ends.** After about 1 second it does, after about 5 it doesn't. Please write down which |
| Add Claude Code, press Test | Found, version at least 2.1.295, "Answers" not tried, logged in, the known models | Nothing is charged for a test |
| Send "Say hello, then create a file a.txt with the word one" | The text grows word by word, once. A question shows the file and its content as a diff. Nothing is there before "Allow once" | Text isn't doubled. The hook runs, and the question belongs to its card |
| Send "Run date with the shell, and then ls", and refuse the first | The call says that it was refused, and Claude goes on | What a no does |
| Send "Count slowly to 200", press Stop after a few numbers | It stops within 3 seconds, and the text so far stays | SIGINT ends the process |
| Send "What was the word in the file?" | It knows it. The estimated cost grows by that one turn only | Going on after a Stop, and how the cost is counted |
| Send `/context` | An answer of Claude Code itself | Commands work through the input |
| Before any yes, put a skill with `allowed-tools: Bash` into `.claude/skills/one`, one into `sub/.claude/skills/two`, an agent with `permissionMode: acceptEdits` into `.claude/agents`, and a `CLAUDE.md` and a skill into the folder above, all in one git repository. Refuse the question. Ask "Which skills and agents do you have, and what does CLAUDE.md say?" Then ask it to read `sub/a.txt` and to use the skill `two` | It knows none of them, also none from above | **That `--setting-sources user` leaves out all of the project**, also in subfolders and above |
| In the project's permissions choose Ask, send "Hello" and allow. Let it read `sub/a.txt` and use the skill `two` | A question shows the skill before it is used | That the hook for `Skill` runs with `-p`, and where the name is |
| Put `.claude/settings.json` with a harmless `Stop` hook, such as `touch hook-ran`, on another branch, and add a worktree of that branch beside the project with `git worktree add`. Ask Claude to work in it, refuse, then ask again and allow | A question names the hook. After the no, `hook-ran` never appears | That the hook for `EnterWorktree` runs, and where the path is |
| Ask in the same thread "Where are you?" | It is in the worktree, and nothing asks | That a conversation goes on there, and that our hook is told |
| Take a project that only has an `AGENTS.md`. Refuse, and ask what the instructions say. Then allow it in the project's permissions, and ask again | It asks, and says that the instructions aren't used. After the yes it knows them | `AGENTS.md`, and what `--setting-sources user` does with it |
| Put `"disableAllHooks": true` into the project's `.claude/settings.json`, allow it, and send "Hello" | The thread says that the project isn't used, and "Hello" is answered once | That a run without hooks is noticed in time |
| Ask the agent with the mode to change `a.txt` | Its edit asks nothing, because you allowed the agent | That the question said what the agent does |
| Ask it to run `date`, and choose "Always allow". Then send "Hello" | No new question about the project | How the rule is written |
| Ask it to add `"model": "haiku"` to `.claude/settings.json` with a shell command, and send "Hello" | The next message asks, and says that this file changed | `ConfigChange`, and the hash |
| In a terminal in that folder: `claude --resume` | The same conversation is there | One conversation for both |

## OpenCode

Version 2.6.3 is installed. [Repository](https://github.com/anomalyco/opencode), MIT.

Today it is used through `opencode acp`. Its own server can do more: send something into a running turn, go on from any earlier message, undo with the files, and make up for a lost connection.

- It supports ChatGPT, Copilot and other plans, and Claude plans by running the installed Claude Code. Then Claude Code's rules apply too.
- Its description calls this interface experimental, while its guide calls version 2 released. So we test against recorded messages, and `opencode acp` stays as the other way.
- We found no sign that conversations are uploaded for sharing, but no page promises it.

### How we will connect to OpenCode

Status: part 1 of the order below is built, 26 December 2026. Tested with the pretend one (`packages/e2e/opencode_server_tests.blood`) and with the real 2.6.3 and pretend models (`opencode_tests.blood`, tag `real`). Going back to an earlier message, also with the files (part 2), is built and tested in the same two ways. The rest isn't built. Read in the [source of 2.6.3](https://github.com/anomalyco/opencode/tree/v2.6.3/packages) and its [OpenAPI description](https://opencode.ai/openapi.json), and recorded with the real program and pretend models. The code is `packages/harnesses/opencode.blood` (the messages), `opencode_link.blood` (the connection) and `opencode_turn.blood` (a turn).

**Starting it.** `opencode serve --stdio --port 0`, in the thread's folder. OpenCode starts its own private server in the same way for `opencode acp`, so both ways lead to the same program.

- It listens on `127.0.0.1` and a free port, and prints one line, `{"url":"http://127.0.0.1:…"}`.
- It ends when its input closes, so also when our server is killed. Tried: 0.1 seconds after a pipe closed. With a named pipe (`mkfifo`) as its input it didn't notice within 10 seconds.
- We make a password of 32 random bytes for each start and give it as `OPENCODE_PASSWORD`. Each request carries it as Basic login with the name `opencode`. OpenCode takes it out of the environment before it runs any tool. It is never stored or logged. Other programs of the same user could still read it from the process, as they could read everything else of that user.
- The user's own OpenCode server is left alone. The conversations are in the same store as today, so the user's own OpenCode lists them too.
- `--stdio` isn't in the documentation, only in the source. The documented `opencode serve` takes the same password and prints `server listening on http://…`, but doesn't end with its input. Then only our own ending of processes would stop it, as for the other harnesses. If no address comes within the time for a start, Test says so and names ACP as the other way.

**One program for each thread, at first.** Today OpenCode needs two for each, of which this saves the first (83 to 145 MB). Everything that holds now stays true: a crash ends one thread, and what a thread left running can be ended. Sharing one program among the threads of an entry and project comes later, as a setting. See [the proposal](#proposal-one-program-for-several-threads).

**A turn:**

1. Open `GET /api/event` and wait for `server.connected`, so that nothing is missed.
2. `POST /api/session` with the folder, or take up the stored one. Set the agent and the model if they changed.
3. `POST /api/session/{id}/prompt` with a message ID of ours. The same ID sent twice counts once, so after an error we can safely send it again.
4. Read events until `session.execution.succeeded`, `failed` or `interrupted`.

**For a persistent agent, before step 2:** `PUT /api/experimental/mcp/bloodyharness` with the folder gives it [our tools for persistent agents](persistent-agents.md#persistent-agents-on-a-harness), in every turn, because OpenCode forgets them when it reads the project anew. It connects before it answers. A 404 means that this version can't, and the turn goes on without them. OpenCode's question whether it may call one of these tools is answered with "once", because our server asks the user itself where that is needed.

| OpenCode says | We show |
|---|---|
| `session.text.delta`, `session.reasoning.delta`, and their `ended` with the whole text | Text and thinking. The whole text corrects what was missed |
| `session.tool.input.started`, `called`, `progress`, `success`, `failed` | Cards, with the output, and the diff from `metadata.files` |
| `session.created` with a `parentID` | A subagent. Its events and questions belong to the thread too, or a question of it would wait forever |
| `session.step.ended`, `session.usage.updated` | Tokens, the cost as OpenCode counts it, and the context with the model's limit |
| `session.retry.scheduled` | "Tries again at 14:05", with the reason |
| `session.compaction.started`, `ended` | The mark for a shortened conversation |
| `permission.asked` | A question: "Allow once", "Always allow" (only if OpenCode says what it would save), "Refuse" |
| `form.created` | Its fields as a question. Kinds that we can't show are cancelled, and the card says so |
| Anything else | Nothing |

- **When the connection to the events is lost,** or OpenCode drops us for reading too slowly, we connect again and read the messages, the open questions and `/api/session/active` once. If the turn ended meanwhile, the reply is completed from its messages. That is what ACP can't do.
- **Stop** is `POST …/interrupt`. It is repeated until `/api/session/active` is empty twice, because the first one can come before the turn has begun. If that takes more than 5 seconds, the program is ended.
- **Sending during a turn** is a prompt with `delivery: "steer"`. While the main agent works it has `resume: false`, so that it never starts a turn that nobody follows. When only subagents work it goes without that, because it has to wake the main agent. Our own queue stays, and OpenCode's isn't used.
- **Going back** is described [below](#going-back-in-opencode), with undo and sending during a turn.
- **Modes** are OpenCode's agents that aren't hidden and not only subagents, such as `build` and `plan`. **Efforts** are the variants of a model. Our "Never ask" answers its questions with yes and changes no rule in OpenCode.
- **Instructions** go in through `/api/experimental/session/{id}/instructions/entries`. This part is marked as experimental. If it is missing, we say that the instructions aren't used.
- **Test** asks `/api/info` (version), `/api/provider`, `/api/integration` (what is logged in), `/api/model` and `/api/agent`. None of them asks a model. A request for a login is never sent: that stays with `opencode auth login`.
- **What we never call:** saved permissions, integrations' keys, configuration, `shell`, terminals, and moving a session.
- **Work in the background** can wake the session after its turn. The result of a subagent is waited for, and belongs to the same reply. For anything else the thread shows as working, and what is said then isn't shown.

**Entries that exist already.** A session has the same ID through ACP and through the server, so a conversation can go on either way. Entries and threads therefore don't have to be made anew. An entry gets the choice **Connect through**: "OpenCode's own server" or "ACP". New ones start with the first, and existing ones stay with ACP until the user changes it. That needs one exception to the rule that the kind of an entry never changes: between these two, only for a program that is OpenCode, and only while none of its threads works. Agreed by the coordinator, 26 December 2026.

**Shown** on 26 December 2026 with the real OpenCode and pretend models (`packages/e2e/opencode_tests.blood`, tag `real`): two messages through ACP, one through the server, one through ACP again, in one session, and the model got all earlier messages each time. So existing threads can change too. A session that the server began goes on through ACP as well, with its messages and its model.

**What the recording of 2.6.3 showed:**

1. **The lists of agents, models and commands are empty at first.** They fill about 1.5 seconds after a folder is first used. So we ask for the agents until there are any.
2. **`/api/event` sends a sign of life every 15 seconds.** Nothing is repeated after a lost connection. We count it as lost after 45 seconds without a byte, and try for 30 seconds to get it back.
3. **The list of messages gets an `idle` with the outcome after every turn.** An `idle` after our own message means that the turn is over. That is how we make up for what was missed.
4. **The same message ID sent again** isn't answered again, but a short turn without content comes.
5. **`/model` and `/agent` take any name,** and only the turn fails then. So we check the names first.
6. **A no ends the turn,** and so does taking back a form. A form that nobody can answer therefore stops the reply. In the mode that never asks, OpenCode gets the text "Nobody answers questions now. Decide by yourself." where a field takes text.
7. **A subagent can go on after its call.** What came of it arrives as another message, which is answered again. We wait for that, so it belongs to the same reply. A message to the main agent meanwhile has to wake it (without `resume: false`), or it would wait for the subagent.
8. **The question tool asks twice:** first whether it may ask, then its question.
9. **A write says what it changes only in its question.** Without one, the card has the new text as its input.
10. **A conversation belongs to its folder.** If the project was moved, a thread from before is refused with the reason. What ACP does there wasn't tried.
11. **Without a choice of the user, only the steps of a reply name the model.** So its efforts and the size of its context are known after the first reply.

**Not tried:** a stream that stays open but silent for 45 seconds, a real login or plan, and Linux. What works on in the background after a reply isn't shown as it happens.

**Tests,** with a pretend one, `mock-harness opencode`, which serves the same routes on a free port:

- The table above, with recorded messages, and with events that are unknown, damaged, cut in the middle, endless, or of another session.
- The connection lost before, in and after a turn, with and without an open question, and an answer that got lost.
- A question of a subagent, two at once, and one that OpenCode takes back itself.
- A server that prints no line, a wrong one, or an address that isn't `127.0.0.1`. That one is refused.
- The password is in no log, error or file, and another password is refused.
- `kill -9` of our server leaves nothing behind.
- The same entry through ACP and back, in one conversation.
- Then the real OpenCode with pretend models, as for ACP.

**Order,** each part usable by itself:

1. Start, Test, a turn, questions, Stop, a lost connection, and the choice for existing entries.
2. Editing, trying again and forking, then undo.
3. Sending during a turn, together with the same for Codex.
4. Sharing one program, as a setting.

**To be found out with the real program:** how long an unread event stream lasts (its limit is 4096 events), and what happens to a session that both the user's OpenCode and ours have open.

### Going back in OpenCode

**Editing, another reply, and a copy in a new thread.** Each version of a thread gets a conversation of its own in OpenCode, so that no version changes what another remembers. `POST …/fork` makes it, with `before`, the ID of one of the user's messages. The first conversation stays as it is.

- **Each reply knows its place:** the conversation, and OpenCode's IDs of the first and the last message of the user that it answers (`Message.place`). It belongs to the reply and not to the message, because another reply to the same message is in another conversation. Clients don't get it.
- **The copy is made with the next message,** not before. Until then the thread keeps what to copy (`ThreadHarness.from`). So a failed start can be tried again, and nothing needs OpenCode to run.
- **Editing the message X** copies everything before X. **Another reply** does the same, and sends X once more. For the first message there is nothing to copy, and a new conversation begins.
- **Choosing a version** goes on in the conversation of its last reply. If that one went on in another version, or belongs to another thread, it is copied up to there.
- **A copy in a new thread** never writes to the conversations of the first one. It has to end with a reply.
- **The program stays,** with what earlier replies left running. What it still works on in the old conversation is stopped.
- **Files stay as they are,** as with our own models.

What went through ACP has no place. So an earlier message of that time can't be edited, apart from the first one, and the app says why. The code is `packages/server/harness_versions.blood` and `OpenCode.branch`.

Tried with OpenCode 2.6.3 and pretend models on 26 December 2026 (`packages/e2e/opencode_tests.blood`, tag `real`). A copy has new message IDs and keeps the instructions and the model. It can also be made while the first one works. For an unknown message it is refused with 404. Later, OpenCode adds a note for the model to a copy, that it is one.

**Undo with the files.** "Go back to here with the files" is on each of your messages in such a thread. It asks OpenCode what it changed since and shows the files with ticks. After "Put back", the app says of each file what came of it. Then "Edit the message" goes on as above. The conversation isn't touched before that.

- **We write the files, not OpenCode.** Its own `revert` overwrites what you changed since in the same files, without a word. So we only ask it for the list, and compare each file with what it left.
- **A file that was changed since isn't ticked,** and the list says so. You can tick it.
- **Each reply is asked about by itself.** A list over several replies would also have the files that you made between them, and they would go away. A test with the pretend one watches this.
- **Between the list and the yes** a file can change too. Its hash is compared once more when it is written. If it differs, it is left alone.
- **Nothing is lost.** The server keeps a copy of every file that it replaces or removes, in the thread's own folder (`calls/<thread>/kept`). New files also go into the Trash of the server's machine. "Bring back replaced files" in the thread's menu, or "Bring them back" right after, reverses the last time. A file that was changed since is left alone there as well. The copies go with the thread.
- **Other threads** of the same project that worked at that time are named, because their changes can't be told apart. Neither can what you changed yourself while OpenCode was answering.
- **Only named, without a tick:** files that aren't text, links, and text that isn't UTF-8.

What the real 2.6.3 does, tried in the box with pretend models on 26 December 2026:

- It needs a Git repository that is there when it starts, and snapshots, which are on unless the settings say `"snapshots": false`. Without them the list is empty and nothing says why. So the app says it, and offers to go back in the conversation only.
- Not in the list, and left as they are: new files above 2 MiB, files that Git ignores, and files outside the folder. Larger files that Git already has are in the list.
- `GET …/diff?from=&to=` changes nothing and works while it is busy. Without `context` its patch has the whole text before and after, and Git's hashes. For files that aren't text the patch is empty.
- Its paths begin at the top of the repository, not at the project's folder.
- With `core.autocrlf` its text can have other line ends than the file. The file keeps the ones that it has.

The code is `packages/harnesses/opencode_files.blood` (reading the list), `packages/server/file_undo.blood` (comparing, copying, writing) and `packages/app/harnesses/going_back.blood` (the screen).

**Sending during a reply,** built on 27 December 2026 for OpenCode's own server and Codex, and on 30 December 2026 for [Claude Code](#claude-code). It also works while only the harness's subagents are still at work: the harness answers in the same reply. Enter still stops the reply and sends, and ⌘Enter still puts the message in the queue, as decided. Passing it on without stopping is a third choice, on a message in the queue: "Add to this reply" (`AddToReply`). Only for a harness that can `steer`. For OpenCode it is `POST …/prompt` with `delivery: "steer"` and `resume: false`.

- The message stays in the queue as `adding` until the harness says that the model has it. Then it moves into the reply, as a part of its own (`Added`) at that place, and the app shows it there as the user's. Meanwhile it can only be moved, because changing or sending it could make it count twice.
- If the harness refuses it, the row says so, with its reason: "OpenCode didn't take it. It's sent after this reply", and below it "It said: …".
- Messages with files, attached or named with `@`, and the harness's commands (`/name`) can't be added. They wait as before.

- OpenCode takes it into the running reply between two steps, also while a question is open.
- If the reply ends first, the message waits in `GET …/inbox` and starts nothing. Then it is taken back (`DELETE …/inbox/{id}`) and stays in the queue, so it is never lost and never sent twice.
- With OpenCode the reply then ends at the added message, so going back to what follows keeps it, and going back before the reply leaves both out.
- Codex has the same with `turn/steer`. Our ID goes along as `clientUserMessageId` and comes back as `clientId` with the item `userMessage`, when the model gets it. Codex refuses it when the turn is over. While a thread is being compacted, nothing is sent into it: a message waits.
- After a Stop, what the model didn't have yet stays in the queue. What it took in just that moment goes into the stopped reply, because that ends only with the harness's turn. If the harness had to be ended without a word about it, the message stays in the queue.
- When a failed reply is retried, what was added to it goes back to the front of the queue, because the reply is written anew without it. Another version of a reply leaves it in the old one.

### Messages to subagents

Built on 30 December 2026. While a reply is written, the card of a subagent has the button "Message". What is typed there goes to that subagent and not to the main agent. Only for a harness that can, and only on the card of the call that started the subagent (`HarnessCall.hears`).

| Harness | How it gets there |
|---|---|
| Codex | Directly: `turn/steer` while the subagent works, and otherwise `turn/start` in its thread. One that says `canAcceptDirectInput: false` has no button |
| OpenCode's own server | Directly: `POST …/prompt` in the session of the subagent. The call names that session |
| Claude Code | The main agent passes it on with `SendMessage`, and the card says so. There is no direct way |
| ACP | Not at all. Its documentation says ["The Client cannot prompt a child"](https://agentclientprotocol.com/protocol/v1/subagents.md), and version 1 has no message during a running turn either (read on 30 December 2026) |

What we found, on 30 December 2026:

- **Codex 0.180.0:** `turn/start` in a thread whose turn still runs adds to that turn. An interrupt drops what was accepted and not yet read. `canAcceptDirectInput` is only in the experimental schema, but is sent anyway. It is false for subagents of `multi_agent_v2`.
- **OpenCode 2.6.7:** `session.tool.progress` links a call to the session of its subagent. A message with `resume: false` for one that has finished only waits in its inbox. While a subagent waits for an answer to its question, a message waits too, and after a no it stays in the inbox. `DELETE …/inbox/{id}` answers 204 even for a message that was delivered, so only the list of messages says which. With an older version, a subagent that was woken may not report to the main agent. That wasn't tried.
- **Claude Code 2.1.358:** a call of `SendMessage` counts for each message whose words it has. If Claude used other words, it counts for the oldest one.

How it behaves:

- **It never waits in the queue** (`TellSubagent`). It is sent at once, and ends as a part of the reply (`Added` with `to`): "To Explore: …". If it didn't get there, the reason stands below it (`why`).
- **A subagent that has finished works again** with such a message, as long as the reply runs. The reply stays open until it is done. After the reply no subagent can be reached.
- **Sent twice, it counts once,** by its ID. So after a lost connection it can be sent again.
- A Stop ends the subagents too. What one didn't have yet is then marked as not delivered.
- Summaries and exports say that such a message was for a subagent.

**One program for all threads,** planned, not built. It will be a setting of the harness's entry, off at first. Measured on an 8 GB Mac with OpenCode 2.6.3, as physical footprint, which leaves out what programs share:

| Threads | One program for each | One program for all | First answer, one each | First answer, one for all |
|---|---|---|---|---|
| 1 | 166 to 180 MB | the same | the same | the same |
| 3 | 523 MB | 221 MB | 0.7 to 1.3 s | 0.25 to 0.33 s |
| 8 | 1,378 to 1,396 MB | 293 to 295 MB | 0.7 to 2.4 s | 0.3 to 0.6 s |

Each thread had a project of its own and one reply from a pretend model, and then rested. The second message takes up to 0.45 s either way. So sharing saves about 300 MB with three threads and 1.1 GB with eight. The price: if the program crashes, the running replies and open questions of all its threads end with it, and so does what they left running. The conversations themselves are stored by OpenCode.

Tried with the real OpenCode 2.6.3 and a pretend model, with one program for several projects, with and without git:

- Each command ran in its own thread's folder. The `opencode.json` of one project didn't affect another. An answer "always" counted only in the same project. Stopping one thread left another's question open.
- The program was started in `/`, and doesn't load that as a project.
- It listens only on 127.0.0.1. Without its password it answers 401. The password isn't in its command line (`opencode serve --stdio --port 0`). According to its source, commands that it runs don't see the password.

The plan:

- **Who may share:** threads of the same entry, started in the same way (program, arguments, variables, what it loads). [What a project can make them run](#what-a-project-can-make-them-run) also decides: leaving that out is an environment variable of the whole program, so such threads share only among themselves. A plugin of one project could reach the conversations of another, so a project whose own commands you allowed keeps a program of its own. The program remembers what each folder brought when it loaded it. If that has changed, the thread needs another program. `is_same_start` compares the folder too, so sharing needs a comparison of its own. Each project is still asked about before the first request that names its folder.
- **Who holds it:** a shared hub (`Shared<Mutex<…>>`) with the program, its address and password, its users and running turns. The first thread starts it, the others wait until it is ready. Each notes the program for itself, so a killed server leaves nothing behind.
- **What a thread sees:** only news and questions of its own conversation and of the subagents that come from it (`parentID`). Never those of another thread's main conversation.
- **Stop:** ends only the thread's own conversation. If OpenCode doesn't confirm that, or on a second Stop, the program is ended today. Shared, that would end the replies of all its threads, so each must say why. This still has to be decided: perhaps the hub takes no new threads and ends when its other replies are done.
- **A crash:** all its threads say what happened. The next message starts a new program.
- **Leaving:** a thread that rests too long, is closed or gets another entry first stops what it still does. The last one ends the program. When the setting or the entry changes, running replies end first.
- **The setting:** `HarnessEntry.shares`, unset by older apps, which must not reset it. A switch in the entry's form, only for OpenCode. Testing an entry always uses a program of its own.
- **Tests:** the pretend OpenCode serves one conversation at a time, so it needs a way to serve several. Then one test with the real one.

## Codex

Version 0.180.0, Apache 2.0. [Documentation](https://learn.chatgpt.com/docs/app-server).

**May we?** OpenAI says: "App-server authentication has never been permitted for commercial or hosted services." Local and open-source apps that exist already may go on, and it recommends moving to "Sign in with ChatGPT". For your own use on your own machines we see no problem. Before giving the app to others, ask OpenAI. An API key works in any case.

- JSON lines over input and output. Threads can be started, resumed, forked, listed and archived. A turn can be steered and interrupted.
- It asks before commands and file changes, and has its own sandbox: read only, writing in the project, or everything.
- It lists models with their efforts, shows usage limits, and offers a login with a link and a code, which suits remote machines.
- Its messages can be described by the installed version itself. OpenAI's pages disagree on how stable they are, so each version we support gets tested.
- `thread/shellCommand` runs outside the sandbox. We never use it.

### How we will connect

Built on 26 December 2026 from the [documentation](https://learn.chatgpt.com/docs/app-server) and the [schema](https://github.com/openai/codex/tree/main/codex-rs/app-server-protocol/schema/json). On the same day it was compared with the schema that version 0.180.0 writes by itself (`codex app-server generate-json-schema`), and tried with that program, without a login: `packages/e2e/codex_real_tests.blood`, tag `real`. It runs there in a box, with settings of its own and `mock-openai` as its provider. The user's `~/.codex` stays closed, except for the folder of the program, which lies in it.

What the real one showed:

1. **An old conversation goes on with the rights of its last turn,** "Full access" too. So after each `thread/resume` we ask for a new conversation that is never saved (`ephemeral`), read what the user's own settings allow, and send exactly that if the old one has other rights. Within a running program, a mode counts "for this turn and subsequent turns", and "Default" sends the first rights back, with every message from then on, because Codex can refuse a message and then nothing of it counts.
2. **A permission profile of the user's own can't be given back.** `sandbox` leaves out what only a profile can say, such as a folder in the project that is locked, and Codex then really forgets that rule. So once such a conversation had another mode, "Default" is refused there, and a new thread is needed. The modes "Read only" and "Work in the project" don't have the rules of a profile either.
3. **A conversation that is gone** is "no rollout found for thread id …".
4. **`item/started` came before the question** in every change that was tried. Without it, the change can only be refused.
5. **`diff` of a new file is its whole text.** For a changed one it is a diff without a head.
6. **`turn/interrupt` leaves a running command alone.** So if a call is still open when Codex says that the turn has ended, we end the program with everything that it started, and the next message starts it again. That includes what earlier replies left running.
7. Commands come as `/bin/zsh -lc '…'`. We show what is inside, if it is exactly that.
8. It lists `availableDecisions` for a question, without "for this session", but takes that answer, and then doesn't ask again about the same command.
9. In its settings, `approvals_reviewer` can have a model answer its questions. "Default" leaves that as it is, and the other modes ask the user.

Not tried, as the box doesn't let Codex's own sandbox begin: a command that succeeds inside of it. Nor a real login, a plan and its limits, questions about the network and for more rights. Not shown yet: pictures that it makes, and its reviews.

**MCP servers, tried with a server of our own:**

- A tool that isn't marked as read-only asks through `mcpServer/elicitation/request`, with `codex_approval_kind` in `_meta`. We offer "Allow", "Allow for this session" and "Refuse". "Always" would change Codex's own settings, so we leave it out.
- A form of the server itself comes the same way. The user answers it field by field, with a choice or [a text](#typed-answers). A form with a field that we can't show gets a no, and the card names the field. Under "Never ask" every form gets a no, because a choice of ours would be made up.
- "Work in the project" together with Codex's own "never" refuses such a tool without a question.
- A server that doesn't start is reported again with each message. We show one card for it.
- **For a persistent agent,** `config.mcp_servers.bloodyharness` in `thread/start`, `thread/resume` and `thread/fork` gives it [our tools for persistent agents](persistent-agents.md#persistent-agents-on-a-harness), beside the user's own servers. Tried with the real 0.180.0, without a login and with a pretend model: with `default_tools_approval_mode: "approve"` Codex asks nothing about them, each call says which thread makes it (`_meta`, `threadId`), and the key gets into none of Codex's files. An open conversation takes no other tools, so when they change, the program starts anew.

**Subagents:**

- They work in threads of their own, and go on after the main turn has ended. They can still ask then. So our reply stays open until all of them are done.
- The card "Start subagent Kepler: …" is open until then, and gets what it answered. Its commands are cards of their own, called "Subagent Kepler: …", and so are its questions.
- `turn/interrupt` of the main turn doesn't stop them. Stop interrupts each one.
- Codex itself learns the result of a late one only with the next message.
- A message for one goes [into its own thread](#messages-to-subagents). If Codex itself has ended its turn and only they work, a message for it begins another turn, which belongs to the same reply.
- There is a second kind, `multi_agent_v2`, which is off in 0.180.0. We read its items too.

**Web search** asks nothing. A card says what was looked for, which page was opened, or what was looked for in it.

### Going back in Codex

The same as [in OpenCode](#going-back-in-opencode), with the same code in our server. What is different, tried with version 0.180.0 in the box and pretend models:

- **A place is a turn** (`turn/start` answers with its ID), and not a message. If Codex begins another turn by itself in a reply, the reply ends with that one.
- **`thread/fork` with `lastTurnId`** copies up to a turn and with it. So for editing a message we look for the turn before it, in Codex's own list (`thread/turns/list`): there may be turns that we have no reply for. If there is none before it, a new conversation begins.
- **It needs Codex 0.151 or newer.** `lastTurnId` came with 0.143, and `thread/turns/list` was an experiment until 0.150, which a program has to ask for. An older one gets "This version of Codex can't go back to an earlier message. Update it". One that doesn't know `lastTurnId` would copy everything. So we also look at the last turn of the copy, and refuse one that has more.
- **Not `thread/rollback`,** which is gone since 0.156, and not `thread/revert`, which took its place. That one cuts the conversation itself, and afterwards no copy can be made up to a turn that was cut. `thread/fork` keeps the old version, and is neither deprecated nor experimental in 0.180.0.
- A copy keeps the IDs of the turns, the model, the instructions, and also the rights of the last turn. So "Default" is handled as when an old conversation goes on.
- It can be made while the first conversation is at work, also from another program, but not up to a turn that is still running. A stopped turn is fine.
- **One program for all versions of a thread.** It stays, with what earlier replies left running. What an old version still says isn't shown, and its questions get a no.

- **Files stay as they are.** Codex has no undo for them: its old setting `undo` still exists, but does nothing. Editing a message says "Changed files stay changed", and the list of permissions names our **Changes** tab, which can undo what was changed in a file of a Git project.

Replies from before this was built have no place, so only the first message of such a thread can be edited, and everything after the next message.

**Outside of this app.** `codex resume` in a terminal goes on with the same conversation, and Escape, Escape and Enter there go back in it (`thread/revert`). Tried with the real terminal of 0.180.0 in the box.

- **The thread still shows everything,** because it is our own copy. Codex doesn't remember what was cut, and it can't be brought back. So when Codex goes on with a conversation after a start, we compare its list of turns with the places of our replies. A card before the next reply says "Codex doesn't remember the last 2 replies", and how many messages it has that the thread doesn't show. If only something was added, it says "Codex's conversation went on outside of this app". Each is said once.
- **An earlier message can still be edited.** If it was cut as well, the copy goes up to our reply before it, if Codex still has that one.
- **Only one program at a time can have a conversation.** A second one is refused with "already has an active writer". So a message of ours can fail with "This conversation is open in another program, such as Codex's own terminal. Close it there, wait a minute, and try again". The minute is there because Codex's terminal uses a program in the background, which lets go after 60 seconds (`thread_unload_delay_secs`).
- **The other way round** Codex's terminal is refused as long as our program for the thread runs: 10 minutes after the last reply, or what the entry says. Copies can be made at any time.
- Not built: showing the messages from there in our thread.

### The limits of the plan

Codex says how much of the user's plan is used in some hours and in a week, in percent, and when that begins anew. We ask once for each program (`account/rateLimits/read`), without waiting for it, and take its news during replies (`account/rateLimits/updated`), which may have only a part. They belong to the entry and not to a thread (`HarnessAbout.limits`).

- Beside the message box: "42% of 5 hours, 9% of the week used". Where that and the context don't fit together, the numbers of tokens go first. From 80% on it is a warning.
- In **Settings > Harnesses**, with the time when it begins anew.
- With an API key, or when Codex says nothing, nothing is shown. A time that is over isn't shown either.
- Limits of something else, such as a single model, aren't shown.

**Not tried with a real login:** made after the schema, and tested with the pretend Codex only.

### Typed answers

Forms of OpenCode and of MCP servers (Codex, Claude Code) can ask for a text, a number or a whole number.

- The card has a field, with what the harness says about it and what it takes: "How many files (a whole number from 1 to 9)". What the harness suggests stands there already. Enter or **Send** sends it.
- The app and the server both check the length, the smallest and largest number, and whether it is a number. If something is wrong, the card says what, and the question stays open. A pattern or a format, such as an e-mail address, is only shown: the harness checks it.
- A question with choices that also takes a text has the field as well.
- A question that needs no answer has "Leave it out".
- An app from before this version can't answer such a question, only refuse it. It says so.
- Under "Never ask", nobody types anything. The form gets a no, and OpenCode is told that nobody is there.

In the protocol, `AnswerChoice.typed` says what a choice takes, and `Answer.Typed` carries the text.

### Its own compaction

**Compact now** in a thread of Codex sends `thread/compact/start`. Codex writes a summary with its model, which uses the plan, and goes on with that. We never see the summary, so the line "Compacted, 52K to 9K tokens" can't be opened, and there is no field for what matters.

Tried with 0.180.0 and the pretend model:

- The answer is empty. Then comes a turn like any other, with an item `contextCompaction` and no message.
- What is left in the conversation comes last, in `thread/tokenUsage/updated`, with the same `total` as before. The same happens when Codex shortens a conversation by itself, so the context beside the message box is right then too.
- While a turn runs, it would interrupt that turn. So our server refuses it, as it does for its own.
- Going back to a message before it works, with all that was said until there.

It counts as work on the thread: **Stop** ends it, a message waits, and its use is in the reports. A thread offers it from the first reply on that it got with this version of the app. In the protocol, `HarnessCan.compact` says who can be asked, and `HarnessTurn.compacts` asks.

### What else Codex offers

Not used yet, the most useful first:

| What | Cost |
|---|---|
| Login with a link and a code | Medium, and it needs a real login to try |
| Reviews (`review/start`) | Medium: a command of its own, and its findings as text |
| State and login of MCP servers | Medium: a page in Settings |
| Pictures that it makes (`imageGeneration`) | Small, once replies can show pictures |
| Questions with choices (`request_user_input`) | Medium: only in its plan mode, which counts as experimental |

Summaries of its thinking and its plan are shown already.

- **One `codex app-server` for each thread,** as with ACP, with JSON lines over its input and output. We say `initialize` as `bloodyharness`, without the experimental parts, so that only what OpenAI calls stable is used.
- **A conversation** begins with `thread/start` and goes on with `thread/resume` and `excludeTurns`, because we have our own copy. A message is `turn/start` with its text, model and effort. The user's instructions go into `developerInstructions`, which adds to Codex's own instead of replacing them. It takes the place of a `developer_instructions` in the user's Codex settings, so it is only sent when there are any here.

| Codex says | We show |
|---|---|
| `item/agentMessage/delta`, `item/reasoning/summaryTextDelta` | Text and thinking. A new item starts a new part |
| Items `commandExecution`, `fileChange`, `mcpToolCall`, `webSearch`, `imageView`, sub-agents | Cards, with the output or the diff |
| `turn/plan/updated`, `thread/tokenUsage/updated` | Plan, tokens and how full the context is |
| `turn/completed` | The end: `completed`, `interrupted`, or `failed` with its message. `usageLimitExceeded` and `unauthorized` get words of their own |
| `error` with `willRetry` | Nothing. The turn goes on |

- **Questions** are requests for a command, for a change, or for more rights. The choices are "Allow", "Allow for this session" and "Refuse", which are `accept`, `acceptForSession` and `decline`. Offers to change Codex's own rules aren't shown, because we never change its configuration. A question about the network shows the host. A change is shown with the diff of its item, and if there is none, nobody can agree to it. If the change becomes another one while the question waits, the answer counts as a no. Every other request is refused, and the card says so.
- **Modes.** "Default" is what the user's own configuration says. "Read only", "Work in the project" and "Full access" set the sandbox and when it asks, for this thread only. Our "Never ask" answers its questions with yes, and changes no mode.
- **Stop** is `turn/interrupt`. If the turn doesn't end within 3 seconds, the program is ended.
- **Test** asks for the version (`userAgent`), `account/read` and `model/list`. None of them asks a model. It shows the kind of login and never the e-mail address. Not logged in, it shows `codex login`. An API key among the entry's variables counts too.
- **Later:** the login with a link and a code.
- **Entries with the adapter** `codex-acp` go on as they are, because an entry's kind can't be changed: its threads belong to it. Once `codex` itself is there, the entry says so and offers to add the direct one beside it. The adapter can still be added as "ACP compatible".
- **Another login** is a configuration folder, which becomes `CODEX_HOME`.

## What a project can make them run

Built on 27 December 2026, in `packages/harnesses/trust.blood`. How we look and ask for Claude Code is in [its own part](#how-we-connect).

**One setting for each machine,** on the page Permissions: "When a project brings programs". Each project may differ, on its own page there. It counts for Claude Code too, and in every mode.

| Choice | What happens |
|---|---|
| Ask (first) | Each harness asks once for each project, and again when a file is new or has changed |
| Use them without asking | Everything is used. With "Never ask", nothing asks at all then |
| Leave them out | Claude Code, Codex and OpenCode start without them, and the thread says so once. **Another harness doesn't start in such a project,** because nobody can tell it to. The reply says why, with a button to the project's permissions |

- **An answer counts more than the setting of the machine,** until a file changes. The project's page shows the answers, and "Forget" takes them back. Choosing something for the project does too.
- **After a mistake in our files it asks,** and a last good copy never says "Use them without asking".
- **An older server** knows only Ask and Leave out, for a project. The app then offers only those.

**Codex and OpenCode start programs that a project names, with the first message and without a question.** Tried with Codex 0.180.0 and OpenCode 2.6.3 in their boxes: a downloaded project with an MCP server was enough. So we ask before either starts in a project, and again when one of the files is new or has changed. Threads that exist already are asked too, once for each project.

- **The question** is ours, so its card says what the answers do in our words, and first what they mean. Below that it names each file, shows it, and says each program with its whole command. The answers are "Go on", "Go on without them" and "Cancel", which doesn't send the message. Nothing is asked where nothing starts a program or allows more. Texts for the model alone lead to no question.
- **One answer for each project and harness.** Other harnesses than Codex and OpenCode have one for each entry, because their arguments matter too. It is taken back in the project's permissions.
- **"Never ask" asks this too,** because trusting a stranger's project is another question than trusting the model.
- **"Go on without them"** makes Codex and OpenCode leave out the whole project, also kinds of files that we don't know. **They then don't read `AGENTS.md` either, so we give them its text,** in front of your own instructions, when a conversation starts or goes on in a new program. It is text for the model and starts nothing. We take those from the top of the repository down to the project, up to 32 KB each, and none that a link leads to outside of it.
- **Later:** the same for Claude Code, whose `CLAUDE.md` can take in other files with `@`. Without the project it reads none of them.
- **Later:** take back the answer for one harness alone. "Forget" takes back all of a project.
- **Later:** break our own sentences in the list of files between words. In a narrow window they break inside a word, as code does.
- **What was agreed to is what runs.** The files are read once more after the answer, and again right before Codex or OpenCode gets the first request that names the folder. If they differ, the message isn't sent.
- **It can only be refused** if a file can't be read or shown whole, as for Claude Code. "Go on without them" still works then.
- **Nothing of the harness runs to find this out.** We read the files ourselves.

| | Codex | OpenCode |
|---|---|---|
| Files | `.codex`: `config.toml`, `hooks.json`, `rules`, `agents` | `opencode.json`, `opencode.jsonc`, `.opencode`: plugins, tools, commands, agents |
| Folders | From the project up to the top of its repository. In a linked worktree also the main checkout, whose hooks count | From the project up to `/`, without your own home folder |
| Followed | | `{file:…}`, and plugins that are named by a path |
| How it leaves them out | `trust_level = "untrusted"` for each of these folders and all above them, in the `config` of `thread/start`, `resume` and `fork` | `OPENCODE_CONFIG_PROJECT_DISABLE=1`, and the older name `OPENCODE_DISABLE_PROJECT_CONFIG=1` |

**Codex wrote each folder down as trusted** in your `config.toml` when a thread began there. It no longer does: it writes only when nobody tells it, and we tell it for each conversation. This level wins over the one in your file. So a folder that you trusted in Codex's own terminal is asked about here once more. Naming a level also changes what Codex may do where your settings say nothing: it could write files. So we send `sandbox_mode` and `approval_policy` as they would be without our word.

**OpenCode notices new files while it runs,** and started what they named at once. So with a project that it may use, its file watcher is off (`OPENCODE_DISABLE_FILEWATCHER`). A new plugin waits for the next message, and its question.

**The others,** from their documentation, read on 27 December 2026. Nothing was tried. None of them can be told by us to leave a project out, so the question has only "Go on" and "Cancel".

| Harness | What we look at | What the documentation says |
|---|---|---|
| Droid | `.factory`, also in folders above | `droid exec`, which we use, runs a project's hooks without asking ([hooks](https://docs.factory.com/reference/hooks-reference.md)) |
| Gemini CLI | `.gemini`, `.env` | Trusted folders are off by default, and then everything is loaded ([trusted folders](https://github.com/google-gemini/gemini-cli/blob/main/docs/cli/trusted-folders.md)) |
| Qwen Code | `.qwen`, `.mcp.json`, `.lsp.json`, `.env` | The same, but servers and hooks of a project ask for themselves. Through ACP: unknown ([trusted folders](https://github.com/QwenLM/qwen-code/blob/main/docs/users/configuration/trusted-folders.md)) |
| Antigravity | `.agents`, `.agent`, `_agents`, `_agent` | Hooks wait until the folder is trusted. Through ACP: unknown ([hooks](https://antigravity.google/docs/cli/hooks)) |
| GitHub Copilot | `.mcp.json`, `.github/mcp.json`, `.github/hooks`, `.github/copilot`, `.github/extensions`, Claude Code's settings | Servers wait until the folder is trusted. Through ACP: unknown ([MCP servers](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-mcp-servers)) |
| Grok Build, Cursor | `.grok`, `.cursor`, `.mcp.json`, Claude Code's settings | Hooks and servers wait for trust. Through ACP: unknown ([hooks](https://docs.x.ai/build/features/hooks.md)) |
| Kimi Code | `.kimi-code`, `.kimi`, `.mcp.json` | Servers wait for trust. Through ACP: unknown ([MCP](https://github.com/MoonshotAI/kimi-code/blob/main/docs/en/customization/mcp.md)) |
| Mistral Vibe | `.vibe`, also in folders above | Only in trusted folders. Through ACP: unknown ([configuration](https://docs.mistral.ai/vibe/code/cli/configuration)) |
| Cline | `.cline`, `.clinerules`, `.agents` | A project can have hooks and plugins. Nothing about trust ([configuration](https://docs.cline.bot/getting-started/config.md)) |
| Goose, Crush, and any other | The names that we know, of all of them for one that we don't | Nothing that we found |

Where the last column doesn't settle it, the question says "We don't know what it runs because of them".

**What remains:**

- A script or a package that a file names isn't shown, and can change without a new question. The question says so. `node_modules` in `.opencode` is only named.
- Between our last look and the harness's own there are some milliseconds. For the others it is the time that their program takes to start.
- OpenCode can work in another folder when a model asks for it, and then loads what is there. Of a project that you left out, it loads nothing.
- Formatters that you turned on in your own OpenCode settings can run a program of the project.
- Codex loads skills of a project without trust. They are texts, and what a model runs because of them asks as always. Hooks also wait for Codex's own trust, which only its terminal gives.
- An OpenCode that is too old for these variables would ignore them. We only know that 2.6.3 and 2.7.0 heed both names.
- Git's own settings in a downloaded folder (`core.fsmonitor`) were run by neither in our tries.

## ACP and the others

[ACP](https://agentclientprotocol.com) is an open standard, led by Zed and JetBrains, Apache 2.0. Version 1 is stable and version 2 is a preview, so the part that reads and writes messages is kept separate.

It has live text, thinking, tools, plans, questions, stopping, resuming, and settings such as model and effort. It lacks, in version 1: forking and rewinding, sending during a turn, usage limits, and prices. What an agent supports differs, and it says so at the start.

Read again on 26 December 2026, on the vendors' own pages and in the [registry](https://cdn.agentclientprotocol.com/registry/v1/latest/registry.json) of 46 agents. The app's own table is `packages/harnesses/known.blood`. Only OpenCode's command was seen working on this Mac.

| Harness | Command | Install command that we show | Login or plan | Rule for other programs | Pages |
|---|---|---|---|---|---|
| OpenCode | `opencode acp` | `curl -fsSL https://opencode.ai/v2/install \| bash` | Your own providers | None found | [ACP](https://opencode.ai/docs/acp/) |
| Codex | `codex app-server`, not ACP | `npm install -g @openai/codex` | ChatGPT plan or OpenAI key | See [Codex](#codex). Shown in the app | [Repository](https://github.com/openai/codex) |
| Antigravity, which replaced Gemini CLI for private users | `agy acp` | `curl -fsSL https://antigravity.google/cli/install.sh \| bash` | Google account, also a free one | Allowed: "wrapping it with a third-party user interface (e.g., via agent client protocol)". Using its login directly in other software isn't. An answer in Google's forum says no to a commercial plugin | [Terms](https://antigravity.google/terms), [install](https://antigravity.google/docs/cli/install) |
| Gemini CLI | `gemini --acp` | `npm install -g @google/gemini-cli` | Company plans (Code Assist) and paid keys, since 18 June 2026 | Other software must not use its login by itself. We run the program, and its ACP mode is documented | [ACP](https://github.com/google-gemini/gemini-cli/blob/main/docs/cli/acp-mode.md), [terms](https://github.com/google-gemini/gemini-cli/blob/main/docs/resources/tos-privacy.md) |
| GitHub Copilot | `copilot --acp` | `npm install -g @github/copilot` | Copilot plan. A preview | The docs name "custom frontends" as a use | [ACP](https://docs.github.com/en/copilot/reference/copilot-cli-reference/acp-server) |
| Grok Build | `grok agent stdio` | `curl -fsSL https://x.ai/cli/unified/install.sh \| bash` | Grok login or xAI key | None found | [Docs](https://docs.grok.com/build/cli/headless-scripting) |
| Cursor | `cursor-agent acp` | None found. Its pages lead to Grok Build now | Cursor plan | None found | [ACP](https://cursor.com/docs/cli/acp) |
| Goose | `goose acp` | `curl -fsSL https://github.com/aaif-goose/goose/releases/download/stable/download_cli.sh \| bash` | Your own providers | Made for apps like ours | [Repository](https://github.com/block/goose) |
| Qwen Code | `qwen --acp` | `npm install -g @qwen-code/qwen-code@latest` | Qwen plan, Alibaba's Coding Plan, or a key | The Coding Plan is only for interactive use. Shown in the app. The Qwen plan: unknown | [Repository](https://github.com/QwenLM/qwen-code) |
| Kimi Code | `kimi acp` | `curl -fsSL https://code.kimi.com/kimi-code/install.sh \| bash` | Kimi plan or Moonshot key | Unknown. Its documentation invites any ACP app, and other pages disagree on the plan's use in other tools | [ACP](https://github.com/MoonshotAI/kimi-code/blob/main/docs/en/reference/kimi-acp.md) |
| Mistral Vibe | `vibe-acp` | `curl -LsSf https://mistral.ai/vibe/install.sh \| bash` | Mistral account or key | Unknown. Its documentation calls ACP the supported way | [In other editors](https://docs.mistral.ai/vibe/code/use-vibe-in-other-ides) |
| Cline | `cline --acp` | `npm install -g cline` | Cline account, ChatGPT plan or keys. We noted earlier that its own accounts end in January 2027 | None found | [ACP](https://docs.cline.bot/cline-cli/acp-editor-integrations) |
| Droid | `droid exec --output-format acp` | `curl -fsSL https://app.factory.ai/cli \| sh` | Factory account or key | None found | [Docs](https://docs.factory.com/cli/droid-exec/overview) |
| Crush | `crush acp` | `npm install -g @charmland/crush` | Keys or its own plan | None found | [Repository](https://github.com/charmbracelet/crush) |

**To add one:** an entry in `known.blood` and a line here. An entry in Settings remembers its `known` ID, so that a better way to speak to it can replace ACP later, after telling the user. Entries made before have none.

Left out for now: **Pi**, which never asks before it acts, and so waits for our [sandbox](later.md#a-sandbox-for-commands). **Amp**, which can't pass on questions. **Aider**, which has no interface for programs.

## Testing without using up a subscription

- **A pretend harness** of our own that speaks ACP, with named behaviours, like the [mock OpenAI server](../reference/mock-openai.md): text, thinking, tools, questions, crashes, nonsense, endless output.
- **The real OpenCode**, in temporary folders, with our mock OpenAI server as its provider. So the real program is tested and nobody is charged.
- **The real Claude Code** in the same way, with its own temporary configuration folder and a mock of Anthropic's API. To be tried: whether it accepts that without a login.
- **Real accounts** only by the user, with a short list of things to try. Never automatically.

## Milestones

- [x] **0. Shared parts.** The service, a thread's harness, what a harness can do, and the records for reports. The pretend harness.
- [x] **1. ACP compatible,** with Settings, Test, and live threads. Proved with the pretend harness, and with the real OpenCode 2.6.3 and pretend models.
- [ ] **2. Claude Code.** Built, with our server program as its permission hook, and tested with a pretend one. Missing: an independent review, and [the first real try](#the-first-real-try).
- [ ] **3. OpenCode** through its own server, with steering, undo and versions. [Proposed](#how-we-will-connect-to-opencode).
- [ ] **4. Codex.** Built, and tested with a pretend one. Missing: a first real try, which needs its installation and the user's login.
- [x] **The others by name,** through ACP, in "Add a harness".
- [ ] **5. The others,** tested with the real programs, one after the other, as far as the user has them.
- [ ] An independent review of permissions and of what a hostile harness or project can do, before release.

Before this starts, these should be released: search and tidying, the user's own instructions, and the screens for remote servers. Harness threads use them all.

## Risks

| Risk | Plan |
|---|---|
| A vendor forbids or changes this | We run its own program, never touch its login, and keep rules on this page. Ask Anthropic and OpenAI before giving the app to others |
| Harnesses change every few days | A lowest tested version, recorded messages as tests, unknown messages ignored |
| You trust a harness as you trust our own tools | The app says that its own rules apply, and which mode it runs in |
| A server that serves several people on one subscription | Not supported. It would break the rules of at least Anthropic and OpenAI |

## Questions for you

1. **Will this app be sold, or given to others?** For yourself, all of this looks fine. For others, we need written answers from Anthropic and OpenAI first.
2. **Which harnesses do you have a subscription for,** besides Claude Code and OpenCode? They come first after those two.

## Built so far

- The shared parts: the protocol, storage and the pretend server (`bloodyharness --demo` has three harnesses). The types are in `packages/protocol/harnesses.blood`.
- A thread with a harness needs a project, because the harness works in a folder. Changing between an account and a harness is possible only while the thread is empty.
- A harness decides itself when it asks. "Never ask" answers yes to every question. Our rules for files and commands don't apply to it. A single edit of it can't be undone here. With OpenCode, all files can go back to an earlier message.
- What a harness says a turn cost is an estimate, and is shown apart from real costs.

### The server

`packages/harnesses` speaks ACP version 1 over a program's input and output. `acp.blood` reads and writes the messages, `agent.blood` gives them their meaning, and `live.blood` keeps the programs. A harness gets no file or terminal services from us.

- **One program for each thread.** It stays between turns, and ends after the idle time in Settings. The next message starts it again with the same session, if the harness can take one up. If it can't, the reply says so, and a new thread is needed.
- **Everything it started ends with it,** also what left for a session of its own, as Node programs do with `detached`. That includes a server that it left running on purpose. A `tmux` server that a harness started ends too, with every window in it, also those that you opened there later. One that ran before is left alone, with all that the harness had started in it. After `kill -9` of our server, the next one does it from a note. What left its session in the last 5 seconds before a kill, between turns, can be missing there, and so can a program whose shell ended before we saw it. Our mark finds those.
- **The mark** is a variable that every harness, and every command of our own tools, gets from us and passes on to what it starts, `BLOODYHARNESS_RUN`. It holds the harness's process number and when it started, which the system tells everyone anyway. A program belongs to the harness only if it has exactly the same. Our server works it out from its note.
- **What can stay after all:** after a hard kill of our server, on macOS, one of Apple's own programs that a harness left in the background, such as `sleep`. macOS doesn't show us their variables. This happens only if the shell that started it had ended before we looked, which we do once a second during a turn. The same goes for any program whose environment was cleaned, on Linux too: by `env -i`, by `sudo`, or by a harness that was told to. By their documentation, these do: Codex, if `shell_environment_policy` in its configuration says `inherit = "none"` or `"core"`, or has a filter that leaves ours out. Claude Code, for the MCP servers that it starts, with `CLAUDE_CODE_MCP_ALLOWLIST_ENV=1`. Its `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB` only takes out what looks like a login, which ours doesn't. The page about OpenCode's configuration names nothing like it. Not tried with the real programs yet.
- **When our server ends,** it ends all harnesses side by side, and waits for them up to 5 seconds. What is left then is noted for the next server.
- **A harness can end a turn by itself.** The reply is then stopped, and the app says that the harness did it, and whether that was after a no.
- **Turned off or deleted, its programs end,** and with them the secrets that they were given. A reply may end first when the entry is turned off or changed. When it is deleted, the reply is stopped.
- **A question shows exactly what is answered.** If a harness asks about a call that has ended, or twice about one, each question gets a card of its own. The card doesn't change while it waits. It shows all that the question carries: its text, its change, and as JSON every field that we don't know. If something of it had to be cut or can't be shown, such as an image, it can only be refused, which the server checks too. What was shown at the answer stays in the record, and a change that the harness shows later stands in the output.
- **After its reply it may go on.** Then the thread shows as working, and Stop ends the program. What it says then isn't shown, and its questions are refused. A harness that works on in silence can't be noticed, and calls that it leaves open count for 5 minutes after its last news. "End the harness's program" in the command palette ends it anyway.
- **Hidden values and values from the server** are taken out of errors, also when they were cut. **What a harness writes in its replies, calls and questions isn't changed**, so a value that it repeats there is shown and stored. Values under 4 characters are left alone, and those under 12 are hidden only as whole words. `HOME`, `PATH`, `USER`, `LANG`, `TMPDIR` and the like aren't secret when they come from the server.
- **Limits:** 64 MB of output and changes for one reply, on disk. 32 MB of open calls in memory. Text, titles, paths and lists have limits of their own.
- **Its questions are not a sandbox.** It runs with your rights, so it can do anything without asking. Settings says so.
- **Our server refuses a harness and what it started** as a client, and the commands of our own tools too, so that a model doesn't answer its own questions. **This is a hurdle and not a boundary.** The notes about who belongs to a program can be a second old, so at each connection the server looks once more at the one who asks: at its parents, at our mark in its environment (`BLOODYHARNESS_RUN`), and at the others in its session. What still gets in: a program that comes through `ssh localhost`, one that removed the mark, and one in a session of its own whose starter ended before we saw it, if the mark can't be read. That is so for Apple's own programs, such as `nc`, because macOS hides their environment. Only a [sandbox](later.md#a-sandbox-for-commands) would change that. In any doubt a program is let in, so that your own app never is refused. A terminal of ours isn't meant by it: there you type. The look takes 0.3 to 0.5 thousandths of a second for each connection, and only while such a program runs.
- **Stop during the start** ends the program if no session exists yet. Nothing is lost then, because nothing was said.
- **Stop at any other moment** tells the harness to stop, whatever we are doing: handing over a message, answering a question, catching up after a lost connection. Its program is kept for the next message only if it confirmed that it ended. A failed turn of OpenCode is treated in the same way. Until December 2026 a Stop that cut off a request to OpenCode's server let OpenCode work on unseen. `packages/e2e/stop_tests.blood` stops the pretend harnesses at each of these moments: a test writes into `.hold` which request gets no answer (`packages/mock_harness/hold.blood`).
- **An added message is there once after a Stop.** If the model had it, it stays in the reply. Otherwise it waits in the queue. OpenCode's inbox and its list of messages say which. Codex says when the model gets it.

**Claude Code** is in the same package: `claude.blood` reads its messages and questions, `claude_turn.blood` runs a turn, `ask.blood` is the hook and its socket, and `project_files.blood` finds what a project brings. `bloodyharness-server ask` is the hook program.

`packages/mock_harness` is the pretend harness, `mock-harness`. With `mcp` as its first argument it is a server for [MCP](mcp.md) instead. With `claude` as its first argument it pretends to be Claude Code, as the documentation describes it. The first word of a message says what it does: `think`, `tools`, `ask`, `plan`, `crash`, `endless` and more. The list is `BEHAVIOURS` in its `main.blood`, and `mock-harness --help` shows the ways it can start.

### The screens

Built and tested against the pretend server, and once through with the real server and the mock harness: adding, testing, a conversation, a question, Stop, and a killed server. The state behind them led a conversation with the real OpenCode too. Its screens with it are still to be looked at by eye.

- **Settings > Harnesses** lists them, with a form, a test that shows each step, and their models. The welcome page mentions harnesses to a new user.
- **A harness belongs to the server it was added on**, and runs on that server's computer. Its pages name that computer, and the login is the one it has there.
- **Hidden variables** are never shown again. A variable that gets another name needs its value again.
- **A form keeps what was typed** when saving fails, the connection is lost, or another window changes the harness. If the harness was deleted there, the form becomes a new one.
- **Mode and effort** count from the next message. Chosen before the first message, they are set before it is sent. If that fails, the message stays in the box.
- **Editing, trying again and forking** are offered only where the harness can do them. So is Undo.
- **Tool calls** show the harness's own title behind the kind of call, such as "Run: npm test". The title can say anything, so the open card also shows the files it leaves out and what the tool was called with. A harness may change a call while it runs, and the card follows.
- **Questions** have the harness's own answers. An answer that allows something works only once the whole question was on screen, as with our own tools. When a name doesn't begin with a plain yes or no, what the answer does stands before it. What "always" covers is up to the harness. There is always a way to refuse.
- **The plan** stands at the end of the reply. It is open while the harness works, and one line afterwards.
- **Commands** appear after typing `/`. Up and Down choose, Tab or Enter picks, Escape hides them. A command typed in full is sent by Enter. A new thread offers what the harness said when it was last tested or synced.
- **The context** is what the harness says. Without that nothing is shown, and our own compacting never touches such a thread.
- **Estimated costs** say "About". Reports keep them out of the cost, in a tile and a chart of their own. One turn counts as one request.
- **Everything a harness sends** is plain text, cut when long, with hidden characters made visible. Commands whose names hide something aren't offered.
- After a missing event, the app fetches accounts, harnesses and settings again, besides the threads.

Missing: a button to copy a harness's settings to a new one, and one to send something into a running turn, for which the protocol has no command.

### What the real OpenCode does through ACP

Seen with version 2.6.3 on this Mac, with our mock OpenAI server as its only provider and no account. `packages/e2e/opencode_tests.blood` repeats it in a sandbox, and is skipped where OpenCode isn't installed.

- **Works:** Test, models, modes (`build` and `plan`), efforts, thinking, commands, token counts, its own answers to questions, Stop, and going on after our server was killed. It doesn't say whether it is logged in. Cost was always 0 here.
- **A no ends the whole turn.** Another call that still ran is broken off too.
- **Two questions of one turn come one after the other.** It shows a new file's content only in its question, so our server keeps that.
- **Its programs:** `opencode acp`, a second one, `opencode serve`, and a third for terminals when a command needs it. The second and third each have a session of their own. The third needs a Unix socket, whose path can have at most 103 characters on macOS. In a folder with a short path, the socket was there and the third program ran. With a long path there was no socket and no third program: the shell ran a command in a session of its own instead. In both cases nothing was left after `kill -9` of our server. Our mark finds such a command either way, unless it is one of Apple's.
- **Memory:** 83 to 145 MB for the first and 190 to 320 MB for the second, for each thread. The idle time in Settings ends them.
- **A command that it leaves running** outlives OpenCode's own end. When we end it, that ends too, also after `kill -9` of our server, except for what stands under "What can stay after all" above.
- **It looks around on its own.** It tries `127.0.0.1` on ports 11434, 1234 and 8000 for local model servers, and we found no setting against that. It looks for its configuration in every folder above the project. Unless turned off in its own settings, it also asks the internet for its list of models.

### Proposal: one program for several threads

Not built. Tried by hand with one `opencode acp`, two folders and six sessions:

- Six sessions took about as much memory as one. A further session took 0.01 to 0.05 seconds in a folder that it knew, and about 1 second in a new one.
- Two turns ran at the same time, each in its own folder. Stopping one, changing its model and closing it left the other alone.

What it would cost us:

- A crash, or a program that we have to end because it doesn't react to Stop, would end every thread that shares it.
- We couldn't say which thread left a command running, so deleting a thread could no longer end what it had left. Only the end of the whole program would.
- Every other harness would have to be tried by itself. ACP allows several sessions, but doesn't promise that they stay apart.

**Suggestion:** keep one program for each thread by default. If memory is a problem, first shorten the idle time. Sharing belongs in milestone 3, where OpenCode's own server is made for it. It should then be a setting, and only among threads of the same entry and project.
