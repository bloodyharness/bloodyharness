# Questions that wait across a restart

Status: built, 2026-12-26. Not tried with the real harnesses yet.

## Goal

A reply asks whether a command may run, and the server restarts before you answer: it was updated, the computer was restarted, or it crashed. Today the reply ends as stopped. Afterwards the question is simply still there.

## What must never happen

1. **A command runs without a yes,** or without a rule that allows it.
2. **A command runs twice.**
3. **A command runs with a yes that was given for something else,** such as an answer to the old question that arrives after the restart, when the file or the rules have changed.
4. **We say "nothing was done" about something that began.** If in doubt, we say that it may have been done partly.

## Our own tools: asked again

**What is saved.** The question already has its record in `calls/<thread>/<call>.json`, saved before anyone sees it, and so is the thread. The record gets one more field, `waits`. It means "asked, and nothing of it has begun". It holds what the reply needs to go on in the same way: the model's settings, the instructions and the list of tools it began with, and its number of steps. No key is in it. An empty file `waiting/<thread>.<call>` makes it quick to find, as `running/` does for commands.

**`waits` is removed before anything of the call begins,** in the same save that today comes before a command or an edit. If that save fails, nothing runs. So it alone decides after a restart: with it nothing had begun, and without it the call is treated as today.

**At the start** the server finds these records. For each one:

1. It holds the thread's lock from the first moment, so no command sees the thread half ready.
2. **The call gets a new ID**, saved before anyone can see it. An answer to the old question then finds no question ("isn't open any more"). That is rule 3, and it needs no change in the protocol.
3. The reply goes on where it was: at a call without a result. It is **judged from the start**, with the files and rules as they are now. So you see the change as it would be made now. The old plan is never run. If the file has changed since the model read it, the call fails as it always does then, and the model hears that and goes on.
4. **It runs without a yes only if you have allowed it since.** The record keeps the rules that asked, and what you had set for the thread, the project and everywhere. Those old settings go through today's rules too. If they would allow it now, then an update of ours has changed what they mean, and that is no yes: you are asked all the same. A rule that refuses it by now refuses it.
5. If you had answered yes and the server died before it began, you are asked once more.

**No loop.** If a question is what brings the server down, it mustn't do so forever. Each start that takes a question up counts in its record, before anything else. A server that is still there after a minute, or that ends normally, also while it takes the question up, sets the count back to 0. After three that weren't, the reply ends as stopped and says so.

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

A harness can also ask in the middle of a call, such as when a command that runs wants to connect somewhere. So we never say that such a call did nothing, only that what it asked for wasn't done.

**A harness can take its question back** and go on without an answer. Then the card stops asking at once, a late yes finds nothing, and `waits` goes before that is shown, because the call may go on. Each says it in its own way:

| | How it says so |
|---|---|
| ACP | `$/cancel_request` with the ID of our open request. We answer with the error `-32800` (its page on request cancellation, read on 2026-12-27) |
| Codex | `serverRequest/resolved`: "answered or cleared". It also comes after our own answer, and then there is nothing left to close (`app-server`, read on 2026-12-27) |
| Claude Code | Our hook program ends, or is ended after its time, and with it the connection |
| OpenCode | `permission.replied`, `form.replied` or `form.cancelled` without an answer of ours |

Before a yes goes to a harness, `waits` is removed too (rule 4). Other calls of the harness that were open say that they may have been done partly.

## An older copy of a thread

If a thread's file is damaged, its last good copy is used, and a backup that was put back can be older still. There a call can wait for an answer although it ran since. Its record knows better, so "nothing was done" is said only if the record still has `waits`, or comes from a version that had none. Otherwise it may have been done.

## Settings that change while a question is open

A yes is for the question that was shown, so what runs is that very plan, also if a rule has become stricter since. But files and variables that you have made secret in the meantime are kept back from it.

## What you see

- **The thread list** shows such a thread of ours as "waiting for you" from the first moment, and one of a harness as failed.
- **The card** has the question with its buttons, and the change as it is now. An open window shows it again when it has connected. If the question isn't from today, the card says when it was asked first, so that nobody allows what they have forgotten. That also holds for a server that never ended, and for harnesses.
- **Stop** works as before. **The queue** waits as before.
- Time while no server ran isn't counted as waiting.

## Not covered

- What you typed as a reason for a no, if the server dies in the moment between your answer and its save. You are asked again.
- A server of an older version that opens such a thread ends the reply as stopped, as it does today. It runs nothing.
- After a power cut, a question can be asked once more although you had answered. But `waits` is never seen again for a command that ran, because its record is written in order before the command starts.

## Tests

- `packages/server/random_tests.blood`: questions, answers and stops at random, a "kill" at a random save, a new server over the same files, many times. Each call runs at most once, never after a no, and never without a yes that was given to exactly this question.
- With the real server and `kill -9`, and with a normal end: the question is there again and its answer counts. An answer with the old ID is refused.
- An edit whose file was changed in between fails, and nothing of it is done.
- A setting that would allow the call by now, once set by the user since and once not. Servers that end soon, later, or normally.
- Each harness: Continue, and then its question.
