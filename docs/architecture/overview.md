# Architecture overview

Status: planned, not built.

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
| `server` | Conversations, provider adapters, storage, API | `protocol`, `http` | `bloodyharness-server` |
| `client` | Connects to a server, starts one if needed | `protocol` | |
| `app` | Window, views, settings | `protocol`, `client`, `ui` | `bloodyharness` |

`server` never depends on `ui`, and `app` never depends on `server`. The package manifests enforce this. `client` is separate from `app` because it is the start of a Blood SDK.

## Rules

1. **The app never touches the data folder or calls a provider.** It sends commands and shows events.
2. **The app's UI thread never does network or file work.** A background task owns the connection.
3. **Adapters are pure.** They turn a conversation into a request, and provider events into ours. One shared function does the network I/O. See [providers](providers.md).
4. **Provider formats stay inside the adapters.**

## More

- [Client and server](client-server.md): the connection, background running, remote use, SDKs
- [Concurrency](concurrency.md): many threads working at once
- [Storage](storage.md)
