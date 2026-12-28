# Architecture overview

Status: every package is built, and the app runs on the real server.

Two programs that exchange lines of JSON over a local socket, or SSH later:

```
 bloodyharness (app)                 bloodyharness-server (headless)
 window, input, view state           threads, providers, keys, files
      │                                   │
      │──── commands ────────────────────►│──► one task per active reply ──► LLM APIs
      │◄─── events ───────────────────────│
      │                                   │
 later: SDKs, other clients               └──► data folder
```

## Packages

| Package | Holds | May depend on | Builds |
|---|---|---|---|
| `protocol` | Commands, events and shared types. No I/O | nothing of ours | |
| `testkit` | Stand-ins for the store and providers, for tests | `protocol` | |
| `mock_openai` | A program that acts like the OpenAI API, for tests and for trying the app | `providers`, `protocol` in tests only | |
| `mock_harness` | A program that acts like another coding harness, for tests and for trying the app | nothing of ours | |
| `e2e` | Tests of the real server program, run by `scripts/check.sh` | `protocol`, `client`, `app` | |
| `store` | Files, config, secrets, threads | `protocol` | |
| `fetch` | One request and its reply: [encrypted ones through the system's `curl`](../decisions/0014-system-curl.md), plain ones by Blood's `http` | `http` | |
| `providers` | Provider adapters, streaming, model sync | `protocol`, `fetch`, `http` | |
| `tools` | Reading, searching and changing files, and running commands, for models. Not connected yet | `protocol` | |
| `harnesses` | Runs other coding harnesses and speaks their protocols | `protocol`, `tools`, `fetch`, `http` | |
| `mcp` | [MCP servers](../phases/mcp.md) for our own models: runs or connects to them, and hides the user's keys in what they say | `protocol`, `tools`, `fetch`, `http` | |
| `server` | Conversations, active replies, connections | `protocol`, `store`, `providers`, `tools`, `harnesses`, `mcp` | `bloodyharness-server` |
| `client` | Connects to a server, starts one if needed, reconnects | `protocol`, `store` (only to find the folders) | |
| `app` | Views, view state, settings screens | `protocol`, `ui` | |
| `desktop` | Native window, connects `app` to `client` | `app`, `client`, `ui.app` | `bloodyharness` |
| `web` (later) | Browser version of `app`, and its gateway | `app`, `ui.web`, `http` | `bloodyharness-web` |

`server`, `store` and `providers` never depend on `ui`, and nothing in the interface depends on `server`. `app` avoids desktop-only features, files and sockets, so the browser version can reuse it. The package manifests enforce this. `client` is separate from `app` because it is the start of a Blood SDK.

## Rules

1. **The app never touches the data folder or calls a provider.** It sends commands and shows events.
2. **The app's UI thread never does network or file work.** A background task owns the connection.
3. **Adapters are pure.** They turn a conversation into a request, and provider events into ours. One shared function does the network I/O. See [providers](providers.md).
4. **Provider formats stay inside the adapters.**

## More

- [Client and server](client-server.md): the connection, background running, remote use, SDKs
- [Concurrency](concurrency.md): many threads working at once
- [Storage](storage.md)
