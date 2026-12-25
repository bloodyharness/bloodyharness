# Later ideas

Notes, not plans. Each needs its own page before work starts. Outside facts were checked on 2026-12-25.

## Suggested order

After projects and tools, and remote servers:

| | Idea | Size | Needs |
|---|---|---|---|
| 0 | [A sandbox for commands](#a-sandbox-for-commands) | Medium to large | An experiment on macOS first |
| 1 | [Token and cost tracking](#token-and-cost-tracking) | Small | |
| 2 | [Installers and signing](#installers-and-signing) | Medium | A decision on TLS |
| 3 | [Attachments and images](#attachments-and-images) | Medium | Message parts |
| 4 | [Search over threads](#search-over-threads) | Small | |
| 5 | [Start at login](#start-at-login) | Small | Installers |
| 6 | [SDK](#sdk) | Medium | A stable protocol |
| 7 | [MCP](#mcp) | Medium | Tools and permissions |
| 8 | [Browser](#browser) | Large | Remote servers, finished screens |
| 9 | [AWS hosting](#aws-hosting) | Medium | An account to test with |

Cost tracking comes first because tools make long replies expensive. Installers come before anything that needs other people to try it. The browser comes late because it repeats every screen in a new place.

## A sandbox for commands

**Value.** Today an approved command can do whatever you can: read your keys, change files outside the project, or even switch off the questions by talking to our server. Rules and questions can't prevent that, a sandbox can. It would also make a mode without questions much safer.

**Difficulty.** Medium to large. macOS has `sandbox-exec`, which works but is marked as deprecated. Linux has namespaces, Landlock and tools such as bubblewrap. Compilers and package managers need caches and the network, so every project needs its own exceptions, and a sandbox that is too strict gets switched off. Start with one rule: write only in the project and in temporary folders, and don't read our own folder. Decide the network separately.

## Token and cost tracking

**Value.** You see what a thread costs before it surprises you.

**Difficulty.** Token counts come with each reply, and the change planned in [phase 3](phase-3.md#change-now) collects them. Prices don't come from the APIs, and we won't guess them. Start with tokens per reply, thread and account. Add cost only for models where you typed a price. Cached and reasoning tokens are counted differently by each provider.

## Installers and signing

**Value.** Others can install the app without building it.

**Difficulty.** Apple requires a paid developer account, signing every program in the app including the server, and [sending it to Apple for checking](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution). We don't know yet whether Blood's programs pass with the "hardened runtime" that this needs. Linux has many package formats, so start with one archive.

**Before that:** decide whether [Blood's unaudited TLS](../decisions/0004-blood-tls-for-development.md) is acceptable for other people's keys. This is the real blocker.

## Attachments and images

**Value.** Ask about a screenshot, a PDF or a file that isn't in a project.

**Difficulty.** Each provider has its own format and size limits, and some models can't read images. A message can be at most 16 MB, so files need their own upload in pieces and their own folder in `data/`. A new `Image` part points to the file. With a remote server, the file has to travel there first. Images must be made smaller before they are first sent, because [history can't change later](../decisions/0011-history-only-grows.md).

## Search over threads

**Value.** Find what you discussed last month.

**Difficulty.** Little at first. The server reads the thread files and returns matches as it finds them. We measured about 1 second to read 1,000 threads of 55 KB. Threads with tools will be larger, so search only messages, not tool output. Add an index file only when this is too slow. Each server searches its own threads.

## Start at login

**Value.** A remote server is ready after a restart, and isn't ended when you log out.

**Difficulty.** A small file for launchd on macOS or systemd on Linux. Both start programs without your shell's environment variables, so accounts that use them would stop working. The app must explain that. The idle setting has to become "never".

## SDK

**Value.** Other programs can use threads, providers and tools without our app.

**Difficulty.** The connection is easy: start `bloodyharness-server connect` and exchange lines of JSON. The work is in keeping promises: a written protocol, a clear rule for changes, and tests that hold it in place. `client` is already the Blood version. Start with one other language and generate its types. Wait until tools have settled the protocol.

A program that answers permission questions by itself removes the person from the design. The SDK must make that a clear choice.

## MCP

**Value.** Connect tools that others have written, such as issue trackers.

**Difficulty.** [MCP](https://modelcontextprotocol.io/specification/latest) uses JSON-RPC, as we do. The version from 2026-07-28 is current. Its own text says tools can run any code and that their descriptions shouldn't be trusted. So every MCP tool must ask, under its own server's name. Projects must not be able to add MCP servers. A changed tool list also breaks [the rule that history only grows](../decisions/0011-history-only-grows.md), so fix the list when a thread starts. Begin with local programs. Remote ones need a login flow.

## Browser

**Value.** Use it from any device without installing anything.

**Difficulty.** The design is in [client and server](../architecture/client-server.md#later-browsers): a separate gateway passes the same messages over a WebSocket. Open problems are proving that `ui.web` handles our text editor and long threads, the size of the page, and safe access. A page that can approve commands is a way to control your machine, so it needs a strong login. Try the interface in a browser early, as a small experiment, to find out whether our screens work there at all.

## AWS hosting

**Value.** Companies that may only use models through AWS.

**Difficulty.** Less than we thought for sign-in: AWS now has [API keys](https://docs.aws.amazon.com/bedrock/latest/userguide/api-keys.html) that work as a normal bearer token, and short ones could come from our sign-in command. Streaming is harder. Anthropic's docs say that the older `bedrock-runtime` address [doesn't send plain server-sent events](https://platform.claude.com/docs/en/build-with-claude/streaming), but that Claude in Amazon Bedrock supports streaming too. Find out first whether the newer address accepts these keys and the format we already read. If so, this is only another hosting option.
