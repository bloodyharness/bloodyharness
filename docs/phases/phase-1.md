# Phase 1: chat

Status: building.

## Scope

**In**

- Add any number of provider accounts, each with its own label, including several of the same type.
- Types: OpenAI, Anthropic, Google, Ollama, and Custom (any OpenAI-compatible endpoint). OpenAI and Anthropic can be hosted on Azure, and Anthropic and Google on Google Cloud.
- Sync each provider's models, add custom ones, and configure any of them. See [providers and models](../architecture/providers.md#model-sync).
- Create, open, rename and delete threads. They survive a restart.
- Send a message and see the reply stream in. Stop or retry a reply.
- A plain chat UI, with Markdown in replies.
- A headless server as its own program, which the app starts and connects to. See [client and server](../architecture/client-server.md).
- Several threads working at once. Switching threads never affects them. See [concurrency](../architecture/concurrency.md).

**Out**

Remote machines, browsers, SDKs, AWS hosting, start at login, projects, tools, attachments, search, installers, Windows.

## Done when

On macOS, and on Linux by the last milestone, a new user can add an account of each type and hosting option, chat over several turns with streaming, stop a reply midway, quit, reopen, and carry on in the same thread.

Also:

- Ten threads can reply at once while the user switches between them, with no reply slowed, lost or mixed up.
- Closing the app during a reply doesn't stop it. The full reply is there on reopening.
- Two accounts of the same type work side by side, each with its own key and models.
- The server meets its [size and speed budgets](../architecture/client-server.md#size-and-speed).
- A syntax error in any one file leaves everything else working.

## UI

```
┌────────────────┬──────────────────────────────────────┐
│ + New thread   │ Thread title          [model ▾]      │
│                ├──────────────────────────────────────┤
│ Thread A  ●    │ You:  ...                            │
│ Thread B       │ AI:   ... (streaming)                │
│                ├──────────────────────────────────────┤
│ Settings       │ [ message editor      ] [Send/Stop]  │
└────────────────┴──────────────────────────────────────┘
```

- Enter sends and Shift+Enter adds a new line.
- The view follows new text only if you are already at the bottom.
- The model picker groups models by account label.
- Settings lists provider accounts, with add, duplicate, edit, delete, **Test connection** and **Sync models**. It also covers model settings, the data folder and when the server stops.
- With no provider configured, the main area leads to Settings.
- The thread list marks threads that are working, finished but unread, or failed.
- A thread's title comes from its first message.

## Milestones

The work is spread over several agents in waves, so milestones 1 to 5 overlap. See [ways of working](../ways-of-working.md#waves-for-phase-1).

Each one ends with `blood check` and `blood test` passing.

**0. Prove the risky parts**, in throwaway code:

- [x] Reach the provider APIs over Blood's TLS (macOS, without keys).
- [x] Stream 40 replies at once from a local test server (macOS).
- [x] JSON lines over a Unix socket and through three nested shells (macOS).
- [x] Bad JSON gets an error and the server carries on (macOS).
- [x] A window that shows events from the server and stays responsive (macOS).
- [x] Start the server detached, close the app, and reconnect to it (macOS).
- [x] Cancel one stream midway while others continue (macOS).
- [ ] Stream one real reply over TLS.
- [ ] The bridge over real SSH.

**1. Core and storage**

- [x] Workspace with the packages in the [overview](../architecture/overview.md#packages).
- [x] Data folder rules, providers, secrets and threads on disk, with the lock and recovery from bad files.

**2. Providers**

- [x] `openai_responses`, `anthropic`, `google_interactions`, then `openai_chat`.
- [x] Azure and Google Cloud hosting, with sign-in by command.
- [x] Model sync, custom models and model settings. Syncing in the background isn't built.
- [x] Tests from recorded streams, including errors and streams cut off midway.

**3. Headless server**

- [x] `bloodyharness-server` with all commands and the event stream.
- [x] Many replies at once, with stop, retry and partial saves.
- [x] The `connect` bridge, start on demand, idle settings, clean shutdown, and recovery after a crash.
- [x] Tests against the real server program: whole conversations, ten threads at once, reconnecting midway, and killing it midway.
- [x] Usable from a shell with plain JSON, and within the size and speed budgets.

**4. Chat UI**

- [x] Thread list with status, conversation, composer, streaming, stop and retry.
- [x] Switching threads while several are working (tested on the in-memory stand-in).
- [x] Markdown in replies.
- [x] Links open in the browser on macOS. On Linux, clicking one copies its address, because Blood's `ui.desktop` can't open links there.
- [ ] Follow the system's dark or light setting. `ui.app` doesn't offer it, so the app starts dark.

**5. Settings UI**

- [x] Provider forms, model sync and settings, connection test, data folder, first-run screen.

**6. Finish on macOS, then Linux**

- [ ] Run "Done when" on macOS with real providers.
- [ ] On the user's Linux machine, tested by hand: the server tests, then the app.
- [x] Project README with setup steps.

## Risks

| Risk | Plan |
|---|---|
| One crash in the server stops every active reply | [Concurrency](../architecture/concurrency.md#if-the-server-crashes) |
| Blood's TLS is unaudited | [Decision 0004](../decisions/0004-blood-tls-for-development.md) |
| TLS 1.3 only, so some custom endpoints may not connect | Show a clear error |
| Linux UI needs a Vulkan driver, `wgpu-native` v29, Clang 19+ and dev packages | Script the setup when we set up Linux |
| Linux UI has no input method under Wayland (affects Chinese, Japanese and Korean input) and no screen reader support | List as known limits |
| Blood is at 0.0.22 and its APIs will change | Pin `toolchain` and upgrade on purpose |

## Open questions

- Proposed decisions waiting for a yes are listed in the [decision index](../decisions/README.md).
