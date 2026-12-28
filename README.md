# BloodyHarness

**One fast, native app for all your AI models and coding agents, on every machine you work on.**

Chat with any provider, let models work in your projects, and run Claude Code, Codex or OpenCode side by side, on your computer, on a server over SSH or in a container. A small background server does the work, so replies carry on when you switch threads or close the window.

Free and open source, for macOS and Linux. No browser engine inside, no account with us, no telemetry.

## What it does

- **Your models.** OpenAI, Anthropic, Google, Ollama and any compatible server, with your own keys. Run many threads at once, attach files and pictures, search everything and see what you use.
- **Your projects.** Models read, edit and run things in your folders. You choose what they may do without asking, and see changes, files and terminals beside the conversation.
- **Your coding agents.** Claude Code, Codex, OpenCode and others that speak the [Agent Client Protocol](https://agentclientprotocol.com), with the logins you already have.
- **Your machines.** Work on servers over SSH and in Docker or Podman containers, also on those servers. Everything is in one list.
- **Your tools.** Connect MCP servers to your models.
- **Your way.** Themes, fonts, saved prompts, permissions and keyboard shortcuts.

## Status

**Early release.** Chat, coding agents, remote machines, containers, files and terminals are used and tested by hand on macOS and Arch Linux. It is young, so expect some bugs, and please [report them](https://github.com/bloodyharness/bloodyharness/issues).

| System | State |
|---|---|
| macOS 15 or newer, Apple silicon | Works |
| Linux, x86-64 | Works on Arch Linux. Other distributions should, and reports are welcome |
| Windows | Not supported. The user interface library we build on only has experimental support for it |

Notifications and the optional sandbox for commands are only on macOS so far.

## Install

The first downloads are being prepared, and will be on the [releases page](https://github.com/bloodyharness/bloodyharness/releases). Until then, build it yourself. You need [Blood](https://github.com/anomalyco/blood) 0.0.25.

**macOS**, with Xcode's command line tools:

```sh
scripts/build-app.sh
open build/BloodyHarness.app
```

**Linux**, with a Vulkan driver:

```sh
scripts/app-on-linux.sh
build/BloodyHarness/bloodyharness
```

The script says what is missing before it builds, and fetches the one library that draws the window.

To look around first, with pretend accounts and replies, add `--demo`:

```sh
build/bloodyharness --demo
```

## Your data

Your threads and settings are plain files in `~/.bloodyharness/`, on your computer or on the machine where a thread runs. Messages go straight to the provider or agent you choose, and nothing goes to us. The app can also look up model prices and new versions of your coding agents in public lists, which you control in Settings.

- **Keys** are kept in a file that only your user can read, or come from environment variables. [Details](docs/decisions/0003-api-keys-in-a-file.md).
- **Connections** use the TLS of Blood, the language this app is written in. It is new and has [not been audited independently](docs/decisions/0004-blood-tls-for-development.md) yet, so we recommend keys with a spending limit.
- **Commands** that a model runs have your user's rights. By default the app asks first.

## Use the server without the app

`bloodyharness-server connect` accepts one JSON command per line and starts the server if needed, so you can build on it. See `build/bloodyharness-server --help` and [client and server](docs/architecture/client-server.md).

## Work on it

Start at [docs/README.md](docs/README.md). To build only the programs and keep their data in the current folder:

```sh
scripts/build.sh
BLOODYHARNESS_DEV=1 build/bloodyharness
```

- Run `blood check` and `blood test` after every change, and `scripts/check.sh` before merging.
- [The mock OpenAI server](docs/reference/mock-openai.md) lets you try the whole app without a real key or a bill.
- `build/latest/start.command` starts the latest version that passed every check, once `scripts/update-latest.sh` has made it. See [what to test by hand](docs/testing-by-hand.md).

## Licence

[MIT](LICENSE)
