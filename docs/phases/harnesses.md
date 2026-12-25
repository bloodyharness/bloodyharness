# Other coding harnesses

Status: ACP compatible harnesses work, tried with a pretend harness and the real OpenCode with pretend models. Claude Code is built after its documentation and tested with a pretend one only: the real `claude` was never started for it. The rest is planned. The facts below come from official pages and source code read on 2026-12-25. Nothing was tried with a real account yet.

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
- **Not installed?** We show the vendor's own install command. We don't install anything by ourselves at first.
- **Not logged in?** We show the command to run on that machine. Codex can also give a link and a code to show in the app.
- **Known ACP harnesses** can later be offered from the [public registry](https://github.com/agentclientprotocol/registry), 46 at the moment.
- An ACP command runs on the server's machine with your rights. So it can come only from your own settings, never from a project, a model or another harness.

A thread then has either a model of a provider, as now, or a harness with one of its models. Changing from one to the other starts a new thread, because each harness keeps its own memory of a conversation.

## What each part of our app does with a harness

The harness runs its own loop and its own tools. We show them, and answer its questions.

| Ours | With a harness |
|---|---|
| Live text, thinking, tool cards | Yes. Its tools become our cards, with a plain card for kinds we don't know |
| Permission questions | The same card. **The harness decides when it asks.** Our mode "Never asks" answers yes for you |
| Our protections for secret and hidden files | **Don't apply**, because the harness uses its own tools. The app says so |
| Stop, queue, drafts, search, export, pin, archive | Yes. They are ours |
| Sending during a reply | Stop and send works everywhere. Steering without stopping: OpenCode, Codex, and some through ACP |
| Edit, regenerate, versions | Only where the harness can fork at a message: OpenCode and Codex. Otherwise only a fork at the end, or nothing |
| Undo of files | OpenCode can, in Git repositories. Ours doesn't know what a harness changed |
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

**One process for each turn:** `claude -p --output-format stream-json --verbose --include-partial-messages`, with the message on its input (`headless`). First `--session-id` with an ID of ours, then `--resume` (`cli-reference`). Model, effort and mode are given each time, because `-p` doesn't restore the mode (`permission-modes`). Stop sends SIGINT, which ends the turn (`headless`). **Guess:** the process then ends by itself. After 3 seconds we end it with everything it started.

**A reply ends with its `result` message,** which closes each turn (`headless`), and not with the process. That one can stay, because it waits for commands that it left in the background, such as a development server (`headless`). The thread then shows as working, as with ACP. "End the harness's program" or Stop ends the process and what it started. So does the idle time, counted from its last word. A question that it asks meanwhile is refused.

- What it says within a second after its result still belongs to the reply, since another turn can follow by itself (`headless`).
- **Guess: the result comes before the background work ends.** If it is held back instead, the reply ends 5 seconds after an answer that calls no more tools, while something runs in the background. Both orders are tested. The cost of such a reply is counted with the next one.
- **A subagent in the background always ends,** and then Claude goes on with its answer (`agent-sdk/typescript`, task messages). So the reply waits for it, and up to 15 seconds longer for the answer to begin.
- **The next message** needs a new process. If the old one still runs, the thread first asks whether to end it, and names the commands that end with it. After a no, the message isn't sent, and says so. "Never asks" ends it.

**A question** comes through a `PermissionRequest` hook, which runs only when Claude Code would ask (`hooks`). We add it with `--settings`, beside the user's own hooks.

1. The hook is our server program, `bloodyharness-server ask`, started without a shell. It gets the question as JSON, and passes it on through a socket that exists only for this turn, in a folder that only this user can open. After `kill -9` of our server that folder stays, until the next turn of Claude Code removes it.
2. The server shows the question, and the answer goes back over the same connection. That is the only way an answer can go.
3. **If anything breaks, it is a no.** Without our server, or when the connection ends before a whole answer, the hook answers "deny". If the hook itself fails or can't start, `"onFailure": "block"` makes that a no (`hooks`, needs version 2.1.295). Without any hook, `-p` refuses what it would have asked (`headless`). That also happens when the user's settings turn all hooks off.
4. **A program that a model started can't answer.** Through the turn's socket it could only ask, never answer. Our main socket refuses harnesses and the commands of our tools, with all that they started. That is a hurdle and not a boundary, see [the server](#the-server). So a question is no sandbox.

**All that a question carries is shown, or it can only be refused,** as with ACP. The input is shown as it is, and a file's change as a diff. Fields that we don't know are shown as JSON, also who asks if that is a subagent. The hook doesn't get the ID of the call (`hooks`), so a question belongs to a call only if the tool and its whole input are the same. Otherwise it has a card of its own. Answers: "Allow once", "Refuse", and what Claude Code suggests to remember, only if we know what it means, with the exact rule and where it is kept.

**What it loads:** everything, as in your terminal: your settings, hooks, MCP servers and skills, and those of the project. The entry shows this, and offers "Only my own", which leaves out the project's settings, hooks and MCP servers (`--setting-sources user`, `cli-reference`). `-p` runs what a project brings **without its question about trusting the folder** (`headless`, `permissions`). So we ask it ourselves, before the first message that would load it:

- It is asked **once for each project**, not for each thread. The server keeps the answer with a hash of each file, and asks again only when one is new or has changed. The question names those files.
- It shows what would run: each setting, command and server, line by line. Values whose names look like secrets are left out, with a sign. A file that is too long or can't be read can only be refused.
- It looks at `.claude/settings.json`, `.claude/settings.local.json`, `.mcp.json`, and at the skills and commands that have hooks, allow themselves tools, or run commands while they load. It also looks at the top of the repository.
- **A no** means "Only my own" for that project. It stays until you change it in the project's permissions. "Never asks" says yes, and that isn't kept as an answer.
- If a file changes while the question waits, it is asked again.
- A script that such a hook starts can change without a new question. So can what Claude Code itself reads later in a turn.

**"Never asks"** answers yes to each question that arrives. It never chooses to remember something. What the user's own rules forbid stays forbidden. We never pass `bypassPermissions` by ourselves. It is one of Claude Code's own modes, for the user to choose.

**Test costs nothing:** it looks for the program, and runs `claude --version` and `claude auth status` (`cli-reference`). Of the second we use only whether it is logged in. "Answers" says "not tried, because it would use your plan". There is no command that lists models, so the names of `model-config` are offered, and others can be typed. Nothing in our app sends Claude Code anything but the user's own messages, so nothing else can cost.

**Cost and tokens** come with the result of a turn. The cost is an estimate, and that of the whole conversation so far (`agent-sdk/cost-tracking`), so we keep it, and count the difference.

Rules that follow from the traps:

- With `ANTHROPIC_API_KEY` in the environment, `-p` pays with it instead of the subscription (`authentication`). The server leaves it out unless the entry says otherwise. `--bare` can't use a subscription (`headless`), so we don't use it.
- What Claude Code sets for its own children is left out, or a server started from inside of it would lose its conversations (`env-vars`).
- Two processes in one conversation can lose messages (`sessions`), so there is one turn at a time.
- We don't read `~/.claude`. We keep our own copy of the conversation.
- Later: `--input-format stream-json` for several turns in one process and for steering. Its requests are documented only through Anthropic's SDKs.

### The first real try

One short conversation on your own plan, with a cheap model such as `haiku`, in a folder without anything important. It needs about seven messages, and settles every guess. The first row matters most, and can be sent once Claude Code is added.

| Do | Expected | Settles |
|---|---|---|
| Send "Start `sleep 120` in the background and tell me when it runs". Then send "Hello" | The reply ends within about 6 seconds, and the thread shows as working. "Hello" first asks whether to end `sleep 120` | **Whether `result` comes before the background work ends.** After about 1 second it does, after about 5 it doesn't. Please write down which |
| Add Claude Code, press Test | Found, version at least 2.1.295, "Answers" not tried, logged in, the known models | Nothing is charged for a test |
| Send "Say hello, then create a file a.txt with the word one" | The text grows word by word, once. A question shows the file and its content as a diff. Nothing is there before "Allow once" | Text isn't doubled. The hook runs, and the question belongs to its card |
| Send "Run date with the shell, and then ls", and refuse the first | The call says that it was refused, and Claude goes on | What a no does |
| Send "Count slowly to 200", press Stop after a few numbers | It stops within 3 seconds, and the text so far stays | SIGINT ends the process |
| Send "What was the word in the file?" | It knows it. The estimated cost grows by that one turn only | Going on after a Stop, and how the cost is counted |
| Send `/context` | An answer of Claude Code itself | Commands work through the input |
| In a terminal in that folder: `claude --resume` | The same conversation is there | One conversation for both |

## OpenCode

Version 2.6.3 is installed. [Repository](https://github.com/anomalyco/opencode), MIT.

- We start our own `opencode serve` on `127.0.0.1` with our own port and password, and leave your shared OpenCode server alone. One is enough for all folders and sessions.
- Requests are described by [OpenAPI](https://opencode.ai/openapi.json). Live events come from `/api/event`. **They aren't repeated after a lost connection**, so we read the messages and open questions again.
- It can steer or queue a message, stop, fork, undo, show changes, answer permission questions with once, always or no, list models with their efforts, and say what is logged in.
- It supports ChatGPT, Copilot and other plans, and Claude plans by running the installed Claude Code. Then Claude Code's rules apply too.
- Its description calls this interface experimental, while its guide calls version 2 released. So we test against recorded messages, and fall back to `opencode acp`.
- We found no sign that conversations are uploaded for sharing, but no page promises it.

## Codex

Not installed here. Version 0.180.0, Apache 2.0. [Documentation](https://learn.chatgpt.com/docs/app-server).

**May we?** OpenAI says: "App-server authentication has never been permitted for commercial or hosted services." Local and open-source apps that exist already may go on, and it recommends moving to "Sign in with ChatGPT". For your own use on your own machines we see no problem. Before giving the app to others, ask OpenAI. An API key works in any case.

- JSON lines over input and output. Threads can be started, resumed, forked, listed and archived. A turn can be steered and interrupted.
- It asks before commands and file changes, and has its own sandbox: read only, writing in the project, or everything.
- It lists models with their efforts, shows usage limits, and offers a login with a link and a code, which suits remote machines.
- Its messages can be described by the installed version itself. OpenAI's pages disagree on how stable they are, so each version we support gets tested.
- `thread/shellCommand` runs outside the sandbox. We never use it.

## ACP and the others

[ACP](https://agentclientprotocol.com) is an open standard, led by Zed and JetBrains, Apache 2.0. Version 1 is stable and version 2 is a preview, so the part that reads and writes messages is kept separate.

It has live text, thinking, tools, plans, questions, stopping, resuming, and settings such as model and effort. It lacks, in version 1: forking and rewinding, sending during a turn, usage limits, and prices. What an agent supports differs, and it says so at the start.

| Harness | Command | Subscription, and its rule for other programs |
|---|---|---|
| Copilot | `copilot --acp` | Copilot plan. The docs name "custom frontends" as a use. A preview |
| Antigravity, which replaced Gemini CLI for private users | `agy acp` | Google account. Its login must not be used outside its own program |
| Gemini CLI | `gemini --acp` | Only company plans and paid keys since June 2026 |
| Cursor | `cursor-agent acp` | Cursor plan. Called "legacy", its successor is Grok Build. Rule unknown |
| Goose | `goose acp` | Your own providers |
| Kimi Code | `kimi acp` | Kimi plan, "interactive use only", so nothing automatic |
| Qwen Code | `qwen --acp` | Qwen plans. Rule unknown |
| Mistral Vibe | `vibe-acp` | Mistral plan or key. Rule unknown |
| Cline | `cline --acp` | ChatGPT plan or keys. Its own accounts end in January 2027 |
| Droid | `droid exec`, exact arguments to be checked | Factory account. Rule unknown |
| Crush | `crush acp` | Keys or its own plan |

Left out for now: **Pi**, which never asks before it acts, and so waits for our [sandbox](later.md#a-sandbox-for-commands). **Amp**, which can't pass on questions. **Aider**, which has no interface for programs. The commands come from documentation and the registry, and only OpenCode's was seen on this Mac.

## Testing without using up a subscription

- **A pretend harness** of our own that speaks ACP, with named behaviours, like the [mock OpenAI server](../reference/mock-openai.md): text, thinking, tools, questions, crashes, nonsense, endless output.
- **The real OpenCode**, in temporary folders, with our mock OpenAI server as its provider. So the real program is tested and nobody is charged.
- **The real Claude Code** in the same way, with its own temporary configuration folder and a mock of Anthropic's API. To be tried: whether it accepts that without a login.
- **Real accounts** only by the user, with a short list of things to try. Never automatically.

## Milestones

- [x] **0. Shared parts.** The service, a thread's harness, what a harness can do, and the records for reports. The pretend harness.
- [x] **1. ACP compatible,** with Settings, Test, and live threads. Proved with the pretend harness, and with the real OpenCode 2.6.3 and pretend models.
- [ ] **2. Claude Code.** Built, with our server program as its permission hook, and tested with a pretend one. Missing: an independent review, and [the first real try](#the-first-real-try).
- [ ] **3. OpenCode** through its own server, with steering, undo and versions.
- [ ] **4. Codex.** Needs its installation on this Mac.
- [ ] **5. The others,** one after the other, as far as the user has them.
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
- A harness decides itself when it asks. "Never asks" answers yes to every question. Our rules for files and commands don't apply to it, and its edits can't be undone here.
- What a harness says a turn cost is an estimate, and is shown apart from real costs.

### The server

`packages/harnesses` speaks ACP version 1 over a program's input and output. `acp.blood` reads and writes the messages, `agent.blood` gives them their meaning, and `live.blood` keeps the programs. A harness gets no file or terminal services from us.

- **One program for each thread.** It stays between turns, and ends after the idle time in Settings. The next message starts it again with the same session, if the harness can take one up. If it can't, the reply says so, and a new thread is needed.
- **Everything it started ends with it,** also what left for a session of its own, as Node programs do with `detached`. That includes a server that it left running on purpose. A `tmux` server that a harness started ends too, with every window in it, also those that you opened there later. One that ran before is left alone, with all that the harness had started in it. After `kill -9` of our server, the next one does it from a note. What left its session in the last 5 seconds before a kill, between turns, can be missing there. On Linux, a process whose parent ended before we saw it can't be recognised.
- **When our server ends,** it ends all harnesses side by side, and waits for them up to 5 seconds. What is left then is noted for the next server.
- **A harness can end a turn by itself.** The reply is then stopped, and the app says that the harness did it, and whether that was after a no.
- **Turned off or deleted, its programs end,** and with them the secrets that they were given. A reply may end first when the entry is turned off or changed. When it is deleted, the reply is stopped.
- **A question shows exactly what is answered.** If a harness asks about a call that has ended, or twice about one, each question gets a card of its own. The card doesn't change while it waits. It shows all that the question carries: its text, its change, and as JSON every field that we don't know. If something of it had to be cut or can't be shown, such as an image, it can only be refused, which the server checks too. What was shown at the answer stays in the record, and a change that the harness shows later stands in the output.
- **After its reply it may go on.** Then the thread shows as working, and Stop ends the program. What it says then isn't shown, and its questions are refused. A harness that works on in silence can't be noticed, and calls that it leaves open count for 5 minutes after its last news. "End the harness's program" in the command palette ends it anyway.
- **Hidden values and values from the server** are taken out of errors, also when they were cut. **What a harness writes in its replies, calls and questions isn't changed**, so a value that it repeats there is shown and stored. Values under 4 characters are left alone, and those under 12 are hidden only as whole words. `HOME`, `PATH`, `USER`, `LANG`, `TMPDIR` and the like aren't secret when they come from the server.
- **Limits:** 64 MB of output and changes for one reply, on disk. 32 MB of open calls in memory. Text, titles, paths and lists have limits of their own.
- **Its questions are not a sandbox.** It runs with your rights, so it can do anything without asking. Settings says so.
- **Our server refuses a harness and what it started** as a client, and the commands of our own tools too, so that a model doesn't answer its own questions. **This is a hurdle and not a boundary.** A program that leaves its family still gets in, and so does one that goes through `ssh localhost`. Only a [sandbox](later.md#a-sandbox-for-commands) would change that. In any doubt a program is let in, so that your own app never is refused. A terminal of ours isn't meant by it: there you type. The look takes about 15 millionths of a second for each connection, and only while such a program runs.
- **Stop during the start** ends the program if no session exists yet. Nothing is lost then, because nothing was said.

**Claude Code** is in the same package: `claude.blood` reads its messages and questions, `claude_turn.blood` runs a turn, `ask.blood` is the hook and its socket, and `project_files.blood` finds what a project brings. `bloodyharness-server ask` is the hook program.

`packages/mock_harness` is the pretend harness, `mock-harness`. With `claude` as its first argument it pretends to be Claude Code, as the documentation describes it. The first word of a message says what it does: `think`, `tools`, `ask`, `plan`, `crash`, `endless` and more. The list is `BEHAVIOURS` in its `main.blood`, and `mock-harness --help` shows the ways it can start.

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
- **Its programs:** `opencode acp`, a second one, `opencode serve`, and a third for terminals when a command needs it. The second and third each have a session of their own.
- **Memory:** 83 to 145 MB for the first and 190 to 320 MB for the second, for each thread. The idle time in Settings ends them.
- **A command that it leaves running** outlives OpenCode's own end. When we end it, that ends too, also after `kill -9` of our server.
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
