# 0015: Give persistent agents on a harness our tools through an MCP server of our own

Status: accepted, 2026-12-30.

**Decision.** While a persistent agent runs on a harness, our server offers it the same tools that persistent agents on our own models have (`delegate_task`, `list_threads`, `ask_user` and the rest), as an MCP server inside our own process. It listens on `127.0.0.1` at a free port, opens with the first message of such a persistent agent, and closes with the server. The code is `packages/server/persistent_agent_door.blood`.

**Why.** A persistent agent on OpenCode had its memory but couldn't delegate work. MCP is the one way to add tools that most harnesses take. We don't use the subagents of a harness for it, because then we would neither see the task nor hold it to the rules for persistent agents.

**One way for all calls.** A call from a harness becomes a call in the reply, and goes through the same code as one of our own models (`Core.handle_call`). So the question before anything is passed on, ranks, limits, cards, and questions that wait are the same, and are written once.

**Who gets in:**

- **A key for each thread,** of 32 random bytes, in the header `Authorization`. It is never in an address, in a program's arguments or in a log, and it is gone when the server ends. Claude Code takes it only from a file: that one lies in the turn's folder, which only the user can open, and goes with the turn.
- **The key alone does nothing.** A call counts only while the harness writes a reply in that thread, and only if the project is a persistent agent at that moment.
- **Only the persistent agent's own conversation.** A subagent is refused:
  - OpenCode says which session calls (`_meta`, `ai.opencode/sessionID`), and so does Codex (`threadId`). A subagent has another one.
  - Claude Code tells our server nothing about it that is documented. But a `PreToolUse` hook of ours hears of each call first, with `agent_id` if it is a subagent's, and refuses that. Without working hooks it gets no tools at all.
- **The server's own socket stays as it was.** It still [refuses programs that a tool started](../phases/harnesses.md#the-server). This door knows the tools for persistent agents and nothing else: no settings, no threads, no commands.

**What it costs:**

- A program of the same user that reads the harness's memory could take the key, and use the tools for persistent agents while that persistent agent writes. Such a program can already do what the user can.
- The request that gives OpenCode the tools is marked `experimental` there. If a version doesn't have it, the persistent agent works on without the tools, and its instructions say so.
- A harness says itself that it calls our tool, besides calling it. We hide its side, by the name of the tool, so that there is one card. If our server never heard of the call, the harness's card is shown.

**Alternatives.**

- **A small program that the harness starts,** which speaks to our socket. Then the socket would have to let in programs that a harness started, which it refuses for good reason.
- **A command for the shell.** A persistent agent without commands couldn't use it, and each call would ask as a command does.
