# Providers and models

Status: chat, model lists, sign-in and the connection test are built in `packages/providers`, and tested with recorded replies and a local server. Not yet tried with real accounts. API details checked 2026-12-25, except OpenAI's event shapes, which we couldn't read in its docs.

## Accounts

You can add any number of provider accounts, including several of the same type. For example: "OpenAI work", "OpenAI personal" and "Azure Sweden".

| Field | Notes |
|---|---|
| ID | Created by the server, never changes |
| Label | Yours to choose and rename. Must be unique, so the picker is clear |
| Type | OpenAI, Anthropic, Google, Ollama or Custom |
| Hosting | Where the models run, with any extra fields it needs |
| Sign-in | See [below](#sign-in) |
| Models | Synced list, custom models and model settings, separate for each account |
| Enabled | Turn an account off without deleting it |

- Threads and messages refer to the account ID and model, so renaming a label breaks nothing.
- The same model in two accounts shows up under both labels.
- **Duplicate** copies an account's settings but not its key.
- **Changing where an account connects removes its key**: another API, hosting, scheme, host or port. `protocol.is_moved` decides, for the app's warning and the server alike. Tokens from a command and keys from an environment variable are not affected, and nor is an account file edited by hand.
- **An account that is off** can't be tested or synced.
- If an account is deleted, its threads stay readable. Sending again asks you to pick another account.

## Type and hosting

An account has a **type**, which is the API its models speak, and a **hosting** option, which is where they run. Azure, Google Cloud and AWS are hosting options, not types.

| Type | Adapter | Hosting options |
|---|---|---|
| OpenAI | `openai_responses` | OpenAI (default), Azure, later AWS |
| Anthropic | `anthropic` | Anthropic (default), Azure, Google Cloud, later AWS |
| Google | `google_interactions` | Google (default), Google Cloud |
| Ollama | `openai_responses` | Any address |
| Custom | `openai_responses` or `openai_chat` | Any address |

Hosting only changes the address, sign-in, a few extra fields and how models are listed. Messages, streaming and errors stay with the type's adapter.

| Type and hosting | Extra fields | Chat endpoint | Sign-in |
|---|---|---|---|
| OpenAI | | `https://api.openai.com/v1/responses` | `Authorization: Bearer` |
| OpenAI on Azure | Resource | `https://{resource}.openai.azure.com/openai/v1/responses` | `api-key`, or a token |
| Anthropic | | `https://api.anthropic.com/v1/messages` | `x-api-key`, plus `anthropic-version` |
| Anthropic on Azure | Resource | `https://{resource}.services.ai.azure.com/anthropic/v1/messages` | `api-key`, or a token |
| Anthropic on Google Cloud | Project, location | `https://{host}/v1/projects/{project}/locations/{location}/publishers/anthropic/models/{model}:streamRawPredict` | token |
| Google | | `https://generativelanguage.googleapis.com/v1beta/interactions` | `x-goog-api-key` |
| Google on Google Cloud | Project, location | `https://{host}/v1/projects/{project}/locations/{location}/interactions` | token |
| Ollama | | `http://localhost:11434/v1/responses` | none locally |
| Custom | | `{base}/responses` or `{base}/chat/completions` | optional Bearer |

- The form shows only the fields the chosen hosting needs. The base URL can be changed for all of them, for company proxies.
- One Azure resource with both OpenAI and Claude models needs two accounts, one per type. They can use the same key.
- **Azure:** the model name in a request is your *deployment* name, not the model's own name.
- **Google Cloud** was formerly called Vertex AI. `{host}` depends on the location: `aiplatform.googleapis.com` for `global`, `aiplatform.{us|eu}.rep.googleapis.com` for `us` and `eu`, and `{location}-aiplatform.googleapis.com` for a region. For Gemini, Google documents only `global`; the others are our assumption.
- **Anthropic's API version** is `2026-10-21`, which no longer accepts `temperature`, `top_p` or `top_k`. If one of those is set, we send the older `2023-06-01` instead, as [Anthropic advises](https://platform.claude.com/docs/en/api/migration-2026-10-21). On Google Cloud the version goes in the request body, and the older one is called `vertex-2023-10-16`.
- **AWS (Bedrock)** is not in phase 1. Check its sign-in and streaming format first, since they may need more than extra fields.
- `openai_chat` exists only because many custom servers don't support Responses. **Test connection** tries Responses first, then Chat Completions, and saves what worked. The user can also choose. Until it has been tested, every reply starts with one or two extra small requests to find out.

## Sign-in

Each account uses one of:

1. **A stored key** in `secrets.json`.
2. **An environment variable**, named per account.
3. **A command that prints a token**, such as `gcloud auth print-access-token` or `az account get-access-token --query accessToken -o tsv`. It must print only the token, within 30 seconds. The server keeps the token in memory until shortly before it expires, or for 5 minutes if it doesn't say, and runs the command again if the provider refuses it.

The third covers Google Cloud and company sign-in on Azure without building a login flow for each. Google Cloud service account files can come later.

A command runs on the server's machine with your permissions, so it can only be set in your own settings. It can't come from an opened project or a browser.

## Our files hold the conversation

OpenAI and Google can store conversations on their side. We send `store: false` and the full history each time. Threads then stay complete in our own files, and a thread can switch provider midway.

## Details to handle

- **OpenAI Responses:** text arrives in `response.output_text.delta`. The end is `response.completed`, `response.incomplete` or `response.failed`. An `error` event can also arrive.
- **Ollama:** Responses needs version 0.13.3 or newer, and Ollama calls its OpenAI support experimental. Its default context window can be far smaller than the model allows, which silently cuts long chats. After each reply we ask `/api/ps` for the real one, see [compacting](../phases/compacting.md#ollama). Show a hint.
- **Anthropic:** `max_tokens` is required: the model's settings, else what the provider reported, else 32,000. The reason for stopping comes in `message_delta`, so the reply ends there. Text arrives in `content_block_delta`. Ignore `ping`, and handle an `error` event in the middle of a stream.
- **Google Interactions:** text arrives in `step.delta`, and the end is `interaction.completed`, whose status can also say it failed or was cut short. Google asks for its thought steps to be sent back in later turns. See [reasoning](#reasoning).
- **Chat Completions:** text is in `choices[0].delta.content`, and the stream ends with `data: [DONE]`. Ignore unknown fields and accept missing ones. The counts of tokens come after the reason for stopping, so the reply ends with them, with `[DONE]` or when the connection closes. A refusal is shown as text and marked as one. A limit is first sent as `max_tokens`, which most custom servers know. If the server answers with the code `unsupported_parameter` for `max_tokens`, the request is sent once more with `max_completion_tokens`, which OpenAI's reasoning models want. Nothing is remembered, so such a model costs one refused request per reply.
- **Smallest limit:** the Responses API takes no output limit below 16. Saving one is refused for OpenAI accounts and for custom ones known to use that API.
- **Errors:** map to a small set (bad key, unknown model, rate limited, out of credit, unreachable, timed out, provider error) and show the provider's own message.
- **Out of credit** means that waiting doesn't help. It is recognised by documented codes only, never by wording:

| Provider | Sign |
|---|---|
| OpenAI | `insufficient_quota`, `credit_balance_exhausted`, and the codes for spend and usage limits |
| Anthropic | HTTP 402, or 429 with `enforced_spend_limit_reached`. A limit you set yourself gives a plain 400 without a code, so it shows as a provider error |
| Google | HTTP 402. A used-up daily quota counts as rate limited |

- **How long to wait** comes from `Retry-After-Ms` or `Retry-After`. The app shows it, but never sends again by itself.
- **Broken streams:** keep the partial text and mark the reply failed. Never retry automatically after text has arrived.
- **Extra request fields** can't change `model`, `messages`, `input`, `stream`, `store` or Anthropic's version. Those are ignored.
- **Time limits:** 10 seconds to connect, then up to 10 minutes of silence, because models think and local ones load slowly.
- **Stopping** is immediate, except while still connecting, when it can take 10 seconds or as long as the DNS lookup.

## Reasoning

Providers hand us a model's reasoning in sealed form and want it back in later turns. We store it beside the reply, in the `extra` of its parts, and only the adapter that made it reads it.

| Provider | Kept |
|---|---|
| OpenAI, and others with Responses | The whole `reasoning` item when it has `encrypted_content`, and the `phase` and ID of the message after it |
| Anthropic | `thinking` blocks with their signature, and `redacted_thinking` blocks |
| Google | `thought` steps with their signature |
| Chat Completions | Nothing, as OpenAI's format has none. Only a note when the text came as `reasoning_content`, see below |

- It goes back only for the latest unbroken run of replies with the same `setup`: a hash of the account, model, address, system prompt and extra fields ([decision 0011](../decisions/0011-history-only-grows.md)). Other replies go back as plain text.
- Reasoning without its seal, or from a reply that was cut off before the text it belongs to, isn't sent.
- If Anthropic says that a block is "bound to a different conversation", the request goes out once more without reasoning. Anthropic documents that sentence as the only sign.
- Searches and other tools that a provider runs itself aren't stored, so reasoning after one isn't sent back either.

### While it arrives

- An adapter announces reasoning as soon as it starts, even without text, and passes each piece on. The complete part always follows and replaces the pieces, also when it is empty.
- If one reasoning part follows another, or a call, that still waits for what comes next, it arrives only as a whole. Otherwise the parts would change places.
- If the reply is stopped, fails or reaches its limit in the middle, the text so far is kept as a part without `extra`. It is never sent back.
- **OpenAI gives a summary only if the request asks for it, and we don't ask.** For Anthropic and Google it depends on the model or the settings. Without a summary there is only "Thinking". OpenAI's models that don't reason refuse the question, and we can't tell them apart yet. Until then, use a model's extra fields:

| Provider | Extra fields |
|---|---|
| OpenAI | `{"reasoning": {"summary": "auto"}}` |
| Anthropic | `{"thinking": {"type": "adaptive", "display": "summarized"}}`, for models with adaptive thinking |
| Google | `{"generation_config": {"thinking_summaries": "auto"}}` |

- On Claude Opus 5.6 and Sonnet 5.6 a block's summary arrives only [after its thinking ends](https://platform.claude.com/docs/en/build-with-claude/thinking/reference/blocks#summaries-that-dont-stream), and no setting changes that.

### Custom servers

Chat Completions servers that show reasoning use different names:

| Server | Field in the stream | Must it go back? |
|---|---|---|
| [DeepSeek](https://api-docs.deepseek.com/guides/thinking_mode) | `reasoning_content` | Yes, with every request that offers tools, or it answers 400 |
| [Moonshot (Kimi)](https://platform.moonshot.ai/docs/guide/use-kimi-k2-thinking-model) | `reasoning_content` | Yes, for its newer models |
| [vLLM](https://docs.vllm.ai/en/latest/features/reasoning_outputs.html) | `reasoning`, earlier `reasoning_content` | Not mentioned |
| [OpenRouter](https://openrouter.ai/docs/use-cases/reasoning-tokens) | `reasoning_details`, and `reasoning` in whole replies | Recommended with tools, not required |
| Ollama | `reasoning`, only seen in its [source code](https://github.com/ollama/ollama/blob/main/openai/openai.go) | Not mentioned |

We send it back only to addresses under `deepseek.com`, `moonshot.ai` and `moonshot.cn`, and to any server whose refusal mentions `reasoning_content`, in a second request. A reply without reasoning that may go back gets an empty text there. Whether these servers accept that isn't documented.

## Counting tokens

`Usage` means the same for every provider: cached and cache-write tokens are part of the input, reasoning is part of the output.

| Provider | What its API does | What we do |
|---|---|---|
| OpenAI Responses | Counts the same way | Copy |
| Chat Completions | Counts the same way. DeepSeek also says `prompt_cache_hit_tokens`, and vLLM calls cache writes `created_cache_tokens` | Copy |
| Anthropic | `input_tokens` leaves out what was read from or written to the cache. `output_tokens` includes thinking | Add the three inputs |
| Google | Thinking and what Google's own tools read are counted apart. Cached tokens are part of the input | Add thinking to the output and tool use to the input |

Doubts that matter for costs:

- **Anthropic and OpenAI** charge cache writes by how long they last. Both report the split, but we keep only the sum.
- **Google** doesn't report cache writes. It will charge for them on Gemini 4 from 12 January 2027. Its documents don't say whether `total_tool_use_tokens` is charged like other input.
- **vLLM** reports cached tokens only when started with `--enable-prompt-tokens-details`. **Ollama** reports no reasoning tokens.
- A server that counts reasoning outside of `completion_tokens` can't be recognised. We only make sure that no part is bigger than its whole.
- A reply that is stopped or breaks off has no counts, though it is charged. Anthropic's count of the input arrives at the start, but isn't used then.

Chat Completions gives counts in a stream only when asked with `stream_options: {"include_usage": true}`. OpenAI, Ollama, vLLM, DeepSeek, Moonshot and Groq document it, and OpenRouter ignores it, so we always send it. If a refusal mentions `stream_options`, the request goes out once more without it. We found no document of a server that refuses it.

Tested with recorded replies only.

## Tools

All four adapters offer tools, read calls and send results back. Tested with recorded-style streams and the mock OpenAI server, not with a real account. The formats are in [tool calls](../reference/provider-tool-calls.md).

- **A call is passed on only when it is complete** and the reply didn't end early. After a cut-off or a refusal, calls are dropped.
- **Every call goes back with exactly one result.** A missing one becomes a text that says so.
- **IDs** are the provider's own while the setup stays the same. Otherwise valid ones are made from ours.
- **Without tools**, for example after they are turned off for a model, earlier calls and results go as marked text.
- **Arguments that aren't valid JSON** go back as `{"INVALID_JSON": "..."}`, as Anthropic advises. Only OpenAI accounts get the original text back.
- **`tools` in your extra JSON** are added to ours.

## Testing a connection

The test uses the cheapest request that needs a valid sign-in:

| Account | Request |
|---|---|
| OpenAI, Anthropic, Google | The model list |
| OpenAI on Azure, Ollama, Custom | An empty chat request, which a server should reject without generating anything. A server that checks the request before the key could hide a bad key |
| Claude and Gemini on Azure or Google Cloud | A 16-token chat with the first custom model, so one must be added first |

## Model sync

Every account can sync its model list, where the provider offers one.

| Provider | Source | What it tells us |
|---|---|---|
| OpenAI | `GET {base}/models` | IDs only, and it includes models that can't chat |
| Anthropic | `GET {base}/models`, paged | ID, display name, input and output limits, capabilities |
| Google | `GET {base}/models`, paged | ID, display name, input and output limits, supported methods |
| Ollama | `/api/tags` | Installed models. Context length and capabilities need `/api/show` per model, which isn't built |
| Custom | `GET {base}/models` if it exists | Usually IDs only |
| OpenAI on Azure | We found no documented way to list deployments with an API key | Type deployment names |
| Claude on Azure or Google Cloud | Not offered | Type the names |
| Gemini on Google Cloud | No documented way found | Type model names |

**When:** after adding a provider, on the **Sync** button, and in the background when the list is over a day old. A failed sync keeps the old list and shows why. One that is cancelled because the server stops leaves no error. If the account was changed while a test or sync ran, its result is dropped. At most 5,000 models are kept for each account.

**Three layers, kept apart, so a sync never loses your changes:**

1. **Synced:** what the provider reported. Replaced on each sync.
2. **Your settings for a model:** display name, hidden, favourite, context size, maximum output, temperature, system prompt, and extra request fields as JSON for anything we don't cover. Unset fields use the provider's default.
3. **Custom models:** IDs you typed. Never removed by a sync.

A synced model that disappears is marked **no longer listed**, not deleted, because threads may use it. Nothing is guessed: unknown limits show as unknown.

## Connections

The server makes provider calls, so `localhost` means the server's machine. With a remote server, Ollama has to be reachable from there.

The server reads environment variables when it starts. A server started from the desktop app may not see variables set in your shell.

`HttpStream` refuses plain `http://` and private addresses by default. Allow them only for a provider whose URL needs it. Show a warning if an API key would go over plain HTTP to another machine.
