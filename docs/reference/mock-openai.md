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
| `mock-reasoning` | Thinks for 2 seconds first. Refuses `temperature`, `top_p` and, in Chat Completions, `max_tokens` |
| `mock-echo` | Repeats the last message, and says which messages and instructions it received |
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

**From the specification or guides:**

- `/v1/responses` (create, get, delete), `/v1/chat/completions` and `/v1/models`, streamed or whole.
- The order and numbering of events, `obfuscation` padding, `include_usage`, and `[DONE]`, which only Chat Completions has.
- `previous_response_id`: earlier messages count as input again, earlier instructions don't carry over.
- Billing and rate limit codes, `Retry-After`, `retry-after-ms` and the `x-ratelimit-*` headers.
- At least 16 for `max_output_tokens`. The limit can run out while a model is still thinking.
- Pages of models: `limit`, `order`, `after`.

**Seen on api.openai.com**, by sending requests without a key on 2026-12-25: the replies to a missing key, an unknown address and a wrong method, and the usual reply headers.

## What we guessed

Nobody has compared these with the real service. Don't rely on them in code.

- The wording of most errors with status 400, 401, 403, 404 and 429, and of the spend limit message.
- Some codes: `invalid_type`, `integer_below_min_value` and others like it, `empty_array`, `missing_scope`.
- The type `rate_limit_error` for `rate_limit_exceeded`.
- 404, not 400, for an unknown model or previous response.
- That a request is checked before the account's credit.
- How Chat Completions fails in the middle of a stream: an `error` object as data. OpenAI's own client library handles that shape.
- HTTP 500 when a model that fails midway is asked for a whole reply.

## What is missing

- **Refused with a clear message:** `background`, `conversation`, `prompt`, structured output, more than one choice, audio, and streaming a stored response.
- **Accepted but ignored:** tools, `stop`, `seed`, log probabilities, images and files.
- **Simplified:** a token is roughly a word, rate limit counts never change, and prompt caching doesn't exist.
- **HTTP:** version 1.1 only, no TLS, and no request bodies in chunks. Requests may be up to 16 MiB.

## What it showed about our providers

`packages/mock_openai/providers_tests.blood` runs the real provider layer against every key and model. "Known gaps in providers" there records the first two gaps, so it fails once they are fixed.

| Gap | Effect |
|---|---|
| Chat Completions sends `max_tokens` | Reasoning models refuse it and want `max_completion_tokens`, so an output limit makes every request fail |
| `max_output_tokens` below 16 is sent as it is | OpenAI refuses the request. The settings give no warning |
| Out of credit and rate limited are the same error kind | Only the message tells them apart. Waiting helps with one and not the other |
| `Retry-After` is ignored | We can't say when to try again |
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
