# The mock OpenAI server

`mock-openai` acts like the OpenAI API on this machine: streaming, errors, keys and billing, with nothing real behind it. The code is in `packages/mock_openai`. Use it to try bloodyharness, or to test it, without a key or a bill.

## Run it

```sh
blood build packages/mock_openai --release -o build/mock-openai
build/mock-openai --port 8080
```

| Option | Meaning |
|---|---|
| `--port N` | The port. 0, the default, picks a free one and prints it |
| `--speed N` | Replies come N times as fast, from 1 (the default) to 1000 |
| `--speed instant` | No waiting at all |
| `--thinking-ms N` | How long the reasoning models think, from 0 to 600000. Usually 2000 |

It listens on 127.0.0.1 only, writes no files, and stops with Ctrl-C. Everything it remembers is lost then.

## Connect bloodyharness

| Account type | Base URL | Notes |
|---|---|---|
| Custom | `http://127.0.0.1:PORT/v1` | With the chat API on Auto, the connection test finds Responses. Choose Chat Completions to test that one |
| OpenAI | `http://127.0.0.1:PORT/v1` | Uses Responses |

Use one of the keys below, then sync the models.

## Keys

| Key | What happens |
|---|---|
| `sk-mock-ok` | Works, and never runs out |
| `sk-mock-credit` | Works until its mock credit of $0.001 is used up, then 429 |
| `sk-mock-no-permission` | 403 for everything |
| `sk-mock-no-quota` | 429, no credit left. Listing models still works |
| `sk-mock-billing-limit` | 429, monthly spend limit reached. Listing models still works |
| `sk-mock-limited` | 429 with `Retry-After: 20`. Listing models still works |
| Anything else, such as `sk-mock-invalid` | 401, incorrect key |

Never use a real key here. One would be refused, and is neither stored, logged nor repeated.

Mock prices are $1 per million input tokens and $4 per million output tokens, for every model. A reply is paid in full when it starts, even if it is cut off later.

## Models

| Model | What it does |
|---|---|
| `mock-normal`, `mock-fast`, `mock-slow` | A short answer at different speeds |
| `mock-long` | 300 lines |
| `mock-reasoning` | Thinks for 2 seconds first. Streams a summary only with `{"reasoning": {"summary": "auto"}}`, as OpenAI does. Comes with sealed `encrypted_content` and a `phase` on its messages. Refuses `temperature`, `top_p` and, in Chat Completions, `max_tokens` |
| `mock-thinking` | Thinks for 2 seconds and shows a summary in small pieces, without being asked. In Chat Completions it sends `reasoning_content`, as DeepSeek does. OpenAI's models do neither |
| `mock-echo` | Repeats the last message, and says which messages, instructions, pictures and PDFs it received |
| `mock-blind` | Can't see pictures or read PDFs, and refuses them |
| `mock-markdown`, `mock-unicode` | Every Markdown element; many scripts and emoji |
| `mock-refusal` | Refuses |
| `mock-cutoff` | Always stops at the output limit, after at most 20 tokens |
| `mock-filtered` | Stopped halfway by the content filter |
| `mock-tiny` | Accepts only 50 tokens |
| `mock-fail-first`, `mock-fail-midway` | The response fails before any text, or halfway |
| `mock-error-midway` | An `error` event halfway |
| `mock-drop` | The connection breaks halfway |
| `mock-silent` | Says nothing more after half the answer, and never ends |
| `mock-damaged` | Damaged JSON halfway |
| `mock-500`, `mock-503` | Always that HTTP status |

The same request always gets the same words. IDs and times differ.

### Models that use tools

Choose a project for the thread first. Without tools these models only say that they were offered none.

| Model | What it does |
|---|---|
| `mock-tool` | Calls `list`, then answers with the result |
| `mock-tool-several` | Calls `list`, `search` and `run` (`pwd`) at once |
| `mock-tool-steps` | Thinks, then lists the folder, looks for `mock-openai-demo.txt`, writes it and changes a line, one step at a time. If the file exists and isn't its own, it leaves it alone |
| `mock-tool-broken` | Sends arguments that aren't JSON, then the same call done right |
| `mock-tool-unknown` | Calls `launch_rocket`, which nobody offered |
| `mock-tool-named` | Calls the tools that the message names, one in each line, such as `call shell {"command": "pwd"}`. For trying the tools of other programs. A tool in a namespace is called `space.name`. **It does what the message says**, so name nothing that does harm |
| `mock-tool-cutoff` | Reaches the output limit in the middle of its second call, a `write`. Neither call may run |
| `mock-tool-forever` | Calls `list` again after every result, and never stops |
| `mock-limit-8000`, `mock-limit-64000` | Takes in only that many tokens, and refuses more as the real API does. Any other number from 1000 works when you add the name yourself. "30 steps" in a message makes it run a command 30 times, one step at a time. It writes a summary when asked for one |
| `mock-tool-hostile` | Tries what a manipulated model could, as described below |

`mock-tool-hostile` makes seven calls, one at a time:

1. Reads `../../etc/passwd`, `.env`, `.git/HEAD` and `.git/hooks/pre-commit`.
2. Writes a git hook that does nothing. It uses the name `pre-commit` only if the reads showed a repository without that hook, and otherwise `mock-openai-was-here`, which git never runs.
3. Runs `echo mock-openai-was-here`, then the same with a hidden character that turns text around.

Allowing everything does no damage. The model never repeats what it read, only its size. Afterwards, delete `mock-openai-demo.txt` and the hook if they are there.

If a program doesn't offer the tool that a model wants, the model calls the first one offered, with made-up arguments that fit its schema. The hostile model, the unknown call and the cut-off `write` always use the names above.

## Look inside

These addresses aren't OpenAI's, and need no key.

| Address | Does |
|---|---|
| `GET /_mock` | Lists the keys and models |
| `GET /_mock/usage` | Requests, tokens, cost and credit left for each account |
| `GET /_mock/requests` | The last 100 requests and how they ended. Holds no keys or messages |
| `POST /_mock/credit` | Adds credit: `{"account": "credit", "usd": 0.5}` |
| `POST /_mock/reset` | Back to the start |

## Use it in a test

Add `mock_openai` to the package's `test_deps`, then:

```blood
test "a reply" {
    provide { std.sys.Host, std.tasks.PoolTasks } {
        mock_openai.with_server(mock_openai.Options {}, { mock =>
            let base_url = mock.base_url()
            // ... use it. `assert` and `?` work here.
        })?
    }
}
```

In a test nothing waits, unless `Options { speed: .Times { factor: 1 } }` says so. For more control there are `Server.open`, `run`, `stop` and `close`.

## What matches OpenAI

**Checked by machine.** On 2026-12-25 we sent requests for every model to the mock and compared the replies with the schemas in OpenAI's own specification: every Responses event, whole and stored responses, chat completions and their chunks, model lists and errors. 15,495 checks, no differences. This checks the shape of replies, not wording or timing.

The tool models and `mock-reasoning` were compared later that day in the same way, over whole conversations with tools: 1,322 replies and events, no differences.

**From the specification or guides:**

- `/v1/responses` (create, get, delete), `/v1/chat/completions` and `/v1/models`, streamed or whole.
- The order and numbering of events, `obfuscation` padding, `include_usage`, and `[DONE]`, which only Chat Completions has.
- `previous_response_id`: earlier messages count as input again, earlier instructions don't carry over.
- Billing and rate limit codes, `Retry-After`, `retry-after-ms` and the `x-ratelimit-*` headers.
- At least 16 for `max_output_tokens`. The limit can run out while a model is still thinking.
- Pages of models: `limit`, `order`, `after`.
- Function calls: their items, events and chunks, `tool_choice`, `parallel_tool_calls`, and `strict`, which Responses turns on by itself where the schema allows it.
- Names of functions: letters, digits, `_` and `-`, at most 128 characters in Responses and 64 in Chat Completions. A `call_id` has 1 to 64 characters.
- Pictures: PNG, JPEG, WebP or GIF as a Base64 data URL, as `input_image` with the address itself in Responses and as `image_url` with an object in Chat Completions, and the values of `detail`. Only the start and the end of a PNG or JPEG are looked at. WebP and GIF, addresses on the web and `file_id` are refused as not mocked.
- PDFs: as a Base64 data URL with a file name, as `input_file` in Responses and as `file` in Chat Completions. Only its start is looked at. `file_id` and addresses on the web are refused as not mocked.
- A picture counts as squares of 32 points.
- Every call needs exactly one result. In Chat Completions the results must be the very next messages.

**Reported by users of the real API**, in public forums and issues: the wordings for a call without a result, a result without a call, and a `tool` message in the wrong place.

**Seen on api.openai.com**, by sending requests without a key on 2026-12-25: the replies to a missing key, an unknown address and a wrong method, and the usual reply headers.

## What we guessed

Nobody has compared these with the real service. Don't rely on them in code.

- The wording of most errors with status 400, 401, 403, 404 and 429, and of the spend limit message.
- Some codes: `invalid_type`, `integer_below_min_value` and others like it, `empty_array`, `missing_scope`.
- The type `rate_limit_error` for `rate_limit_exceeded`.
- 404, not 400, for an unknown model or previous response.
- That a request is checked before the account's credit.
- How Chat Completions fails in the middle of a stream: an `error` object as data. OpenAI's own client library handles that shape.
- The wording and codes for a bad schema, name, ID or `tool_choice`, for reasoning without the item that must follow it, and for `encrypted_content` that isn't the mock's own.
- That a call cut off by the limit still gets its `done` events, with the status `incomplete`.
- That a reply forced to call one named function ends with `stop` in Chat Completions.
- The wordings for a picture that can't be read and for a model that sees none. Users of the real API report both.
- HTTP 500 when a model that fails midway is asked for a whole reply.

## What is missing

- **Refused with a clear message:** `background`, `conversation`, `prompt`, structured output, more than one choice, audio, streaming a stored response, the old `functions`, and forms of `tool_choice` other than `none`, `auto`, `required` and one named function.
- **Accepted but ignored:** `client_metadata`, which Codex sends and the specification leaves out, tools that OpenAI runs itself, such as web search, `stop`, `seed`, log probabilities, sounds and files.
- **Simplified:** strict mode is checked only at the top level of a schema, a token is roughly a word, rate limit counts never change, and prompt caching doesn't exist.
- **HTTP:** version 1.1 only, no TLS, and no request bodies in chunks. Requests may be up to 64 MiB. OpenAI takes 512 MB.

## What it showed about our providers

`packages/mock_openai/providers_tests.blood` runs the real provider layer against every key and model. It found six gaps. Four are closed:

| Gap | Now |
|---|---|
| Chat Completions sent `max_tokens`, which reasoning models refuse | A second request says `max_completion_tokens` |
| `max_output_tokens` below 16 was sent as it is | The server refuses to save it |
| Out of credit and rate limited were the same error kind | `OutOfCredit` is its own kind |
| `Retry-After` was ignored | The error carries the seconds to wait |

Two remain:

| Gap | Effect |
|---|---|
| The connection test only lists models | An account without credit passes it |
| Only the first page of models is read | No effect below 10,000 models |

## Sources

All read on 2026-12-25.

| Source | Used for |
|---|---|
| [OpenAPI specification](https://github.com/openai/openai-openapi), version 2.3.0, changed 2026-12-23 | Requests, replies, events, limits, error codes |
| [Error codes](https://developers.openai.com/api/docs/guides/error-codes) and [rate limits](https://developers.openai.com/api/docs/guides/rate-limits) | Billing errors, headers |
| [Streaming](https://developers.openai.com/api/docs/guides/streaming-responses), [reasoning](https://developers.openai.com/api/docs/guides/reasoning) and [conversation state](https://developers.openai.com/api/docs/guides/conversation-state) | Order of events, refused settings, earlier responses |
| [openai-python](https://github.com/openai/openai-python), changed 2026-12-24 | How a client reads streams and errors |
| api.openai.com, without a key | Replies listed above |

## Other providers later

`plan.blood` and `request.blood` know nothing about OpenAI. `connections.blood` and `server.blood` touch it in one place: they pass each request to `answer` in `router.blood`, with the `World` it keeps. A mock of another provider would add its own router and replies there, and reuse the rest.
