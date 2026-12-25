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

## Open until the research is done

- Which harnesses speak ACP themselves, which need an adapter, and what ACP can't show.
- Whether each company allows its subscription login to be used through another program.
- For each harness: finding and installing it, login, models, permissions, sessions, and testing without using up a subscription.
