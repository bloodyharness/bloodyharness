# Providers and models

Status: planned, not built. API details checked 2026-12-25; confirm again when building each adapter.

## Adapters

We use each provider's current recommended API. See [decision 0009](../decisions/0009-current-provider-apis.md).

| Provider | Adapter | Chat endpoint | Auth | Default base URL |
|---|---|---|---|---|
| OpenAI | `openai_responses` | `POST {base}/responses` | `Authorization: Bearer` | `https://api.openai.com/v1` |
| Ollama | `openai_responses` | same | none locally | `http://localhost:11434/v1` |
| Custom | `openai_responses` or `openai_chat` | `/responses` or `/chat/completions` | optional Bearer | entered by the user |
| Anthropic | `anthropic` | `POST {base}/messages` | `x-api-key`, `anthropic-version` | `https://api.anthropic.com/v1` |
| Google | `google_interactions` | `POST {base}/interactions` | `x-goog-api-key` | `https://generativelanguage.googleapis.com/v1beta` |

`openai_chat` exists only because many custom servers don't support Responses. **Test connection** tries Responses first, then Chat Completions, and saves what worked. The user can also choose.

## Our files hold the conversation

OpenAI and Google can store conversations on their side. We send `store: false` and the full history each time. Threads then stay complete in our own files, and a thread can switch provider midway.

## Details to handle

- **OpenAI Responses:** text arrives in `response.output_text.delta`. The end is `response.completed`, `response.incomplete` or `response.failed`. An `error` event can also arrive.
- **Ollama:** Responses needs version 0.13.3 or newer, and Ollama calls its OpenAI support experimental. Its default context window can be far smaller than the model allows, which silently cuts long chats. Show a hint.
- **Anthropic:** `max_tokens` is required, so take it from the model's settings. Text arrives in `content_block_delta`. Ignore `ping`, and handle an `error` event in the middle of a stream.
- **Google Interactions:** text arrives in `step.delta`, and the end is `interaction.completed`.
- **Chat Completions:** text is in `choices[0].delta.content`, and the stream ends with `data: [DONE]`. Ignore unknown fields and accept missing ones.
- **Errors:** map to a small set (bad key, unknown model, rate limited, unreachable, timed out, provider error) and show the provider's own message.
- **Broken streams:** keep the partial text and mark the reply failed. Never retry automatically after text has arrived.

## Model sync

Every provider type can sync its model list.

| Provider | Source | What it tells us |
|---|---|---|
| OpenAI | `GET {base}/models` | IDs only, and it includes models that can't chat |
| Anthropic | `GET {base}/models`, paged | ID, display name, input and output limits, capabilities |
| Google | `GET {base}/models`, paged | ID, display name, input and output limits, supported methods |
| Ollama | `/api/tags`, then `/api/show` per model | Installed models, context length, capabilities |
| Custom | `GET {base}/models` if it exists | Usually IDs only |

**When:** after adding a provider, on the **Sync** button, and in the background when the list is over a day old. A failed sync keeps the old list and shows why.

**Three layers, kept apart, so a sync never loses your changes:**

1. **Synced:** what the provider reported. Replaced on each sync.
2. **Your settings for a model:** display name, hidden, favourite, context size, maximum output, temperature, system prompt, and extra request fields as JSON for anything we don't cover. Unset fields use the provider's default.
3. **Custom models:** IDs you typed. Never removed by a sync.

A synced model that disappears is marked **no longer listed**, not deleted, because threads may use it. Nothing is guessed: unknown limits show as unknown.

## Connections

The server makes provider calls, so `localhost` means the server's machine. With a remote server, Ollama has to be reachable from there.

The server reads environment variables when it starts. A server started from the desktop app may not see variables set in your shell.

`HttpStream` refuses plain `http://` and private addresses by default. Allow them only for a provider whose URL needs it. Show a warning if an API key would go over plain HTTP to another machine.
