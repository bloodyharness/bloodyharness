# Other coding harnesses

Status: ACP compatible harnesses work, tested with a pretend harness only. The rest is planned. The facts below come from official pages and source code read on 2026-12-25. Nothing was tried with a real harness or a real account yet.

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

| Need | Way | State |
|---|---|---|
| Live text, thinking and tools | `claude -p --output-format stream-json --verbose --include-partial-messages`, one process for each turn | Documented |
| Same conversation | Our own `--session-id` first, then `--resume`. `--fork-session` to fork | Documented |
| Permission questions | A `PermissionRequest` hook passed with `--settings`. It runs only when Claude Code would ask, and answers allow or deny, or with a changed input. Our server program can be that hook, and passes the question to the app | Documented |
| Stop | SIGINT ends the turn | Documented |
| Model, effort, permission mode | `--model`, `--effort`, `--permission-mode` for each turn | Documented |
| Logged in? | `claude auth status` prints JSON | In its help |
| Commands, skills, agents, tools | The first message of each run lists them | Documented |
| List of models | No command for it. The names `opus`, `sonnet` and so on always work, and full names can be typed | Gap |
| Cost and tokens | In the last message of a turn. The cost is an estimate | Documented |
| Several turns in one process, changing the model in the middle | `--input-format stream-json`. The format is documented only through Anthropic's SDKs for TypeScript and Python | Later, if starting for each turn is too slow |

Traps:

- If `ANTHROPIC_API_KEY` is in the environment, `-p` uses it, so you would pay for the API instead of using your subscription. The server removes it unless the entry says otherwise.
- `--bare` can't use a subscription.
- Two processes in one session can lose messages, so one turn at a time.
- Its files under `~/.claude/projects` may change format at any time. We keep our own copy of the conversation and don't read them.
- A hook gets no ID of the tool call, so matching a question with its card needs care.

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
- [ ] **2. Claude Code.** Our server program as its permission hook.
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

`packages/mock_harness` is the pretend harness, `mock-harness`. The first word of a message says what it does: `think`, `tools`, `ask`, `plan`, `crash`, `endless` and more. The list is `BEHAVIOURS` in its `main.blood`, and `mock-harness --help` shows the ways it can start.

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
