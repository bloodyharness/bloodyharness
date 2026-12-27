# Compacting long conversations

Status: built, 2026-12-25, and tested with the mock server only. Asked for by the user after testing: with a model set to 64,000 tokens, work should go on by itself when that is full.

## What happens

When a conversation gets close to the model's limit, the server asks a model for a summary. From then on the model gets the summary and the newest part, instead of everything. **You keep everything:** all messages stay in the thread, in search and in exports.

A line in the conversation shows where it happened: "Compacted, 52K to 9K tokens". Clicking it shows the summary, so you can see what the model still knows.

It is on by default and asks nothing.

## How it is kept

- A message gets a **mark** at a place in it, with the summary, the tokens before and after, the model that wrote it, and what it covers. Marks are only added, never changed.
- A request is built from the newest mark on the path shown: our own text and tools, your instructions, the summary, then everything after the mark exactly as it was sent.
- So [decision 0011](../decisions/0011-history-only-grows.md) still holds. After a mark a new history begins, and that one only grows. Sealed reasoning from before a mark is not sent again, except to Google: it wants its thought signatures back unchanged, so the parts that stay word for word keep theirs.

## When

The server compares what the next request needs with what the model can take:

- **Needed:** the tokens of the last request, as the provider counted them, plus an estimate for what is new. The estimate uses this thread's own ratio of bytes to tokens.
- **Available:** the limit. It is your own setting for the model, then the provider's, then the price list's, then the one for unknown models. If a model has refused less, or Ollama says that it takes in less, that counts.
- It compacts from **80%** on. This can be set from 20 to 90%, for everything and for a model. What is left is the room for the reply.

**No request is sent that needs more than 90% of the limit by our estimate**, so the setting takes no more than 90 either. Sizes are estimates until the provider has counted, and each count corrects the next estimate for this thread. A limit you set can therefore not be promised to the last token: very dense new text can need more than we think. The longest reply is lowered too, when it would go over a limit that you set.

## Every path

| Path | What happens |
|---|---|
| You send a message and it is nearly full | Compact first, then answer. The new message is never part of the summary |
| **In the middle of a long reply with tools** | Compact between two steps, then go on with the same task. A tool call and its result always stay together. Your message that started the task stays word for word |
| The provider says "too long" although we thought it fits | Compact and try once more. For this thread the server remembers that the real limit is lower |
| The limit isn't known | Only the case above. Settings can give a limit for unknown models |
| You switch to a model with a smaller limit | Compact before the first request to it |
| One tool result is larger than what is left | It is shortened before it is sent the first time, to a quarter of the limit, or 40% for all results of one step. A note says how to read the rest |
| Your message alone is too large | It is refused with the sizes, and stays in the message box |
| Instructions and tools alone nearly fill the limit | Compacting can't help. A clear message says so |
| The part to summarise is itself too large for one request | It is summarised in pieces, each with the summary so far |
| The summary fails: network, limit, empty, refused | Try again as for any request. Then the reply ends with the reason, **Continue** if it had begun, and **Retry**. Nothing is lost. A summary that was cut off is taken on the second try |
| The summary doesn't help enough | Compact once more and keep less. Then stop and say so. It can never go round in circles |
| You press Stop while it compacts | It stops at once. No mark is made |
| You send, queue or edit while it compacts | As during a reply |
| The app is closed | It goes on in the server |
| The server is killed | The mark is saved in one piece with the thread, or isn't there. The next request compacts again |
| Regenerate or edit a message before the mark | That version has no mark, and may get its own |
| Switch between versions, fork | Each path has its own marks |
| Continue and Retry | Go on after the mark |
| Undo of an edit from before the mark | Works. The model is told, as today |
| Files the model had read before the mark | It must read a file again before changing it, because it no longer knows the text |
| Several threads at once | Independent of each other |
| A [harness](harnesses.md) such as Claude Code | It compacts by itself, so we never do. **Compact now** asks Codex to do it now ([how](harnesses.md#its-own-compaction)). The other harnesses can't be asked, so it isn't offered there, and is refused |
| Ollama | See below |

### Ollama

Ollama leaves out the start of a request that is too long, and doesn't say so. It takes no limit through the API we use. After each reply the server therefore asks it which limit the loaded model has (`/api/ps`), and remembers it for the thread.

- If something was left out, the reply ends with an error: raise the context length in Ollama's settings, or try again. Trying again compacts first.
- So the first request that is too long is noticed, not prevented. Setting the model's context size here prevents it.
- **No real Ollama was tried**, only a stand-in server.

## The summary

It is written for going on with the work: what you want, in your words where they matter; decisions and rules you gave; what was done, with files and commands; what was tried and failed; the present state; and what comes next. Paths, names and error messages stay exact.

- By default the model of the thread writes it, so nothing goes to another company. Another model can be chosen.
- It gets no tools.
- The newest part stays word for word, about a fifth of the limit.
- **It can't give permission.** Tool results can hold text that tries to steer the model. The summary's request says that this is data, and permissions are decided by the server anyway, never by what a summary claims.
- Its cost and tokens are recorded, and shown apart in Reports.

## Settings

| Setting | Default |
|---|---|
| Compact by itself | On |
| From how full | 80%. A model can have its own |
| How much of the newest part stays | 20% of the limit |
| Who writes the summary | The thread's model |
| Your own words for the summary, such as "always keep the test results" | Empty |
| Limit for models that don't say theirs | Not set |

Switched off, the thread says that it is full and offers **Compact now**.

**Compact now** is also in the thread's menu and in ⌘K, with an optional hint about what matters. Settings > General > Long threads has the settings.

## Tests

- End to end: a task that needs over three times the limit ends by itself, with Responses and Chat Completions, whether or not the server knows the limit. The mock server refuses what is over its limit.
- A conversation that begins with a summary is valid for the APIs of OpenAI, Anthropic and Google, checked with stand-in servers.
- The paths in the table: `compact_tests.blood` in `packages/server`.
- After `kill -9` while it works or compacts, the thread opens and goes on.
- What the app shows: `compacting_tests.blood` in `packages/app`.
- **Still to do by hand, with a real model: does it still know what matters after compacting?** No test can tell that.
