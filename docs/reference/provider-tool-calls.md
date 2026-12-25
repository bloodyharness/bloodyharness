# Tool calls in each provider's API

What [phase 3](../phases/phase-3.md) needs from each API. Read in the official docs on 2026-12-25. Nothing here has been tried with a real account.

"Not confirmed" means we looked and the docs didn't say.

## The formats

| | OpenAI Responses | Anthropic Messages | Google Interactions | Chat Completions |
|---|---|---|---|---|
| Tool definition | `{type: "function", name, description, parameters, strict}` | `{name, description, input_schema}` | `{type: "function", name, description, parameters}` | `{type: "function", function: {name, description, parameters}}` |
| A call starts | `response.output_item.added`, item type `function_call` | `content_block_start`, block type `tool_use` | `step.start`, step type `function_call` | `delta.tool_calls[]`, matched by `index` |
| Arguments arrive | `response.function_call_arguments.delta` | `content_block_delta` with `input_json_delta`, field `partial_json` | `step.delta` with `arguments_delta`, field `arguments` | `function.arguments` in later chunks |
| A call is complete | `response.output_item.done`, with the whole item | `content_block_stop` | `step.stop` | The chunk with `finish_reason` |
| The reply ends for tools | `response.completed`. Look for `function_call` items | `stop_reason: "tool_use"` | `interaction.completed` with status `requires_action` | `finish_reason: "tool_calls"` |
| Match a result by | `call_id` (not `id`) | `id` | The step's `id` | `id` |
| Send a result as | Item `{type: "function_call_output", call_id, output}` | `{type: "tool_result", tool_use_id, content, is_error}` in a `user` message | Step `{type: "function_result", name, call_id, result: [{type: "text", text}]}` | Message `{role: "tool", tool_call_id, content}` |
| Say that a tool failed | In the text | `is_error: true` | `is_error: true` | In the text |

- One reply can hold several calls in all four APIs. Each needs its own result.
- Arguments arrive as pieces of JSON text. They may not be valid JSON, so check them after the last piece.
- **Anthropic:** all results go in one `user` message, right after the calls and before any other text.
- **Ollama:** its Responses API lists tools, streaming and reasoning summaries. Whether arguments arrive in pieces, and whether it returns encrypted reasoning: not confirmed.

Sources: OpenAI [function calling](https://developers.openai.com/api/docs/guides/function-calling) and Chat Completions [chunks](https://developers.openai.com/api/reference/resources/chat/subresources/completions/streaming-events) and [messages](https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create). Anthropic [streaming](https://platform.claude.com/docs/en/build-with-claude/streaming) and [handling tool calls](https://platform.claude.com/docs/en/agents-and-tools/tool-use/handle-tool-calls). Google [function calling](https://aistudio.google.com/docs/function-calling) and [streaming](https://aistudio.google.com/docs/streaming). [Ollama](https://docs.ollama.com/api/openai-compatibility).

## Found while building

- **OpenAI Responses:** send `strict: false`. Left out, strict mode turns on where the schema allows it. Names may have 128 characters, and `call_id` 1 to 64.
- **OpenAI Chat Completions:** names may have 64 characters. GPT-6 Astra and GPT-6.1 Sol don't support function calls there.
- **OpenAI's `phase`** is documented for every message that had one. We send it back only within the latest run of replies with the same setup.
- **Anthropic:** calls are safe to run only after the stop reason `tool_use`.
- **Google:** `is_error` on results is documented. We don't know whether a call without its signature is accepted after switching models.

## Reasoning that must be sent back

We send `store: false`, so nothing is remembered for us. Each provider hands us its reasoning in a sealed form and expects it back.

| | What to keep | Arrives in |
|---|---|---|
| OpenAI | The whole `reasoning` item with `encrypted_content`. Also `phase` on assistant messages | `response.output_item.done`. The copy in `output_item.added` may be incomplete |
| Anthropic | Each `thinking` block with its `signature`, even when its text is empty, and each `redacted_thinking` block | `signature_delta`. A redacted block arrives whole in `content_block_start` |
| Google | Each `thought` step with its `signature`. Built-in tools can have signatures too | A `step.delta` of type `thought_signature`, last before `step.stop` |
| Chat Completions | Nothing in the standard format | |

- **During a tool call it is required.** Anthropic answers 400 if only some of a turn's blocks come back. OpenAI and Google say to send everything back.
- **In later turns** Anthropic recommends it, and OpenAI and Google ask for it.
- **OpenAI returns `encrypted_content` by default** with `store: false`. The older `include: ["reasoning.encrypted_content"]` is still accepted.

Sources: OpenAI [reasoning](https://developers.openai.com/api/docs/guides/reasoning) and [conversation state](https://developers.openai.com/api/docs/guides/conversation-state). Anthropic [thinking blocks](https://platform.claude.com/docs/en/build-with-claude/thinking/reference/blocks) and [thinking with tools](https://platform.claude.com/docs/en/build-with-claude/thinking/reference/tool-use). Google [thinking](https://aistudio.google.com/docs/thinking) and [function calling](https://aistudio.google.com/docs/function-calling).

Built, without tools: see [reasoning](../architecture/providers.md#reasoning).

## Changing earlier history breaks it

This shapes our storage, so it matters more than the formats.

**Anthropic** ties each thinking block to everything before it: the system prompt, the tool list and every earlier message. If any of that changes, newer models [answer 400](https://platform.claude.com/docs/en/build-with-claude/preserved-thinking/prefix-checks). One reworded tool description is enough. Its rules:

- Send the same system prompt and tools for the whole conversation, and only add at the end.
- The blocks you send must be an unbroken run. You may leave out the oldest, the newest or all of them, but not one from the middle.
- Shorten a tool result before sending it the first time, never later.
- Text that other people can edit belongs only in a tool result. That includes files such as `AGENTS.md`. See [changing tools or instructions](https://platform.claude.com/docs/en/build-with-claude/preserved-thinking/change-tools-or-instructions).
- Blocks from a model the new one can't read are dropped without an error. Some models' blocks work only in the account that made them.

**OpenAI** can [drop saved reasoning](https://developers.openai.com/api/docs/guides/deployment-checklist) that follows an edit, and also says to shorten results before the first send. It drops reasoning when you switch to another model family.

**Google** says to send thought steps back unchanged, also after switching models. What happens otherwise: not confirmed.
