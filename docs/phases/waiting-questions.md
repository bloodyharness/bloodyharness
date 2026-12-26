# Questions that wait across a restart

Status: design, 2026-12-26. Nothing of it is built yet.

## Goal

A reply asks whether a command may run, and the server restarts before you answer: it was updated, the computer was restarted, or it crashed. Today the reply ends as stopped. Afterwards the question is simply still there.

## What must never happen

1. **A command runs without a yes,** or without a rule that allows it.
2. **A command runs twice.**
3. **A command runs with a yes that was given for something else,** such as an answer to the old question that arrives after the restart, when the file or the rules have changed.
4. **We say "nothing was done" about something that began.** If in doubt, we say that it may have been done partly.

## Our own tools: asked again

**What is saved.** The question already has its record in `calls/<thread>/<call>.json`, saved before anyone sees it. The record gets one more field, `waits`. It means "asked, and nothing of it has begun". It holds what the reply needs to go on in the same way: the model's settings, the instructions and the list of tools it began with, and its number of steps. No key is in it. An empty file `waiting/<thread>.<call>` makes it quick to find, as `running/` does for commands.

**`waits` is removed before anything of the call begins,** in the same save that today comes before a command or an edit. If that save fails, nothing runs. So it alone decides after a restart: with it nothing had begun, and without it the call is treated as today.

**At the start** the server finds these records. For each one:

1. It holds the thread's lock from the first moment, so no command sees the thread half ready.
2. **The call gets a new ID**, saved before anyone can see it. An answer to the old question then finds no question ("isn't open any more"). That is rule 3, and it needs no change in the protocol.
3. The reply goes on where it was: at a call without a result. It is **judged from the start**, with the files and rules as they are now. So you see the change as it would be made now. The old plan is never run.
4. A rule that allows it by now lets it run, as in any reply. If you had answered yes and the server died before it began, you are asked once more.

**A normal end of the server** no longer ends such a reply. It saves the thread as it is and leaves the record. That also holds for a server that ends because nobody uses it.

**If it can't go on,** because the account, the model or the project is gone or was changed so that the provider wouldn't accept the rest of the reply, the reply ends as stopped. The result of the call says that nothing was done, and why.

## Harnesses: Continue

A harness runs its own loop, and its program is gone with the server. Nobody can answer the old question any more. We don't start the program again by ourselves: that would cost money and work on files without anyone asking for it.

So the reply ends as failed, with "The server was restarted before you answered, so nothing was done of what was asked. Continue, and … asks again if it still needs to." **Continue** is the button that a paused reply already has. It keeps the reply, goes on in the harness's own conversation, and tells it that the last question was never answered. The harness decides whether it asks again, and that is a new question.

| | Conversation goes on by | Then |
|---|---|---|
| Claude Code | `--resume` | its hook asks us again |
| OpenCode | the same session, both ways of connecting | it asks again |
| Codex | the same thread | it asks again |
| Others through ACP | loading the session, if they can | otherwise Continue says that the conversation is lost, as today |

Before a yes goes to a harness, `waits` is removed too (rule 4). Other calls of the harness that were open say that they may have been done partly.

## What you see

- **The thread list** shows such a thread of ours as "waiting for you" from the first moment, and one of a harness as failed.
- **The card** has the question with its buttons, and the change as it is now. An open window shows it again when it has connected.
- **Stop** works as before. **The queue** waits as before.
- Time while no server ran isn't counted as waiting.

## Not covered

- What you typed as a reason for a no, if the server dies in the moment between your answer and its save. You are asked again.
- A server of an older version that opens such a thread ends the reply as stopped, as it does today. It runs nothing.
- The files are as old as the disk is after a power cut. A question can then be asked once more, but `waits` is never seen again for a command that ran, because its record is written in order before the command starts.

## Tests

- `packages/server/random_tests.blood`: questions, answers and stops at random, a "kill" at a random save, a new server over the same files, many times. Each call runs at most once, never after a no, and never without a yes that was given to exactly this question.
- With the real server and `kill -9`, and with a normal end: the question is there again and its answer counts. An answer with the old ID is refused.
- An answered edit after the file was changed in between: the new question shows the new difference.
- Each harness: Continue, and then its question.
