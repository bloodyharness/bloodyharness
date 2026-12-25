# Other coding harnesses

Status: being planned, 2026-12-25. Research on each harness is under way. Building starts after the features now in progress are released.

## Goal

Run other coding harnesses, such as Claude Code and OpenCode, through our server, and see and control them live in our app.

## Decided by the user

- Our **server** starts the harness, on the machine where the server runs. The harness uses the login and subscription of that machine.
- The app shows everything **live**: text, thinking, tools, questions.
- Everything is **configurable**: setup, models, permissions and the rest.
- Harnesses are added **like model providers**: any number of them, several of the same kind too, each with its own name and settings.
- Besides the known ones, there is a type **ACP compatible**, for any program that speaks the [Agent Client Protocol](https://agentclientprotocol.com). It is to harnesses what "OpenAI compatible" is to model providers.

## Adding one

Proposal, to be checked against the research:

| Type | You enter |
|---|---|
| Claude Code, OpenCode, Codex and others we know | Usually nothing. The server looks for the program, and shows its version and whether it is logged in |
| ACP compatible | A name, the command with its arguments, and environment variables if needed |

Each entry has a **Test** that shows its steps: program found, version, answers, logged in, models. Two entries of one type can use different configuration folders, for example for work and private logins, where the harness allows that.

An ACP command runs on the server's machine with your rights. So it can come only from your own settings, never from a project, a model or another harness.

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

## Open until the research is done

- Which harnesses speak ACP themselves, which need an adapter, and what ACP can't show.
- Whether each company allows its subscription login to be used through another program.
- For each harness: finding and installing it, login, models, permissions, sessions, and testing without using up a subscription.
