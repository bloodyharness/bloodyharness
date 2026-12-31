# BloodyHarness

**One fast, native app for all your AI models and coding agents, on every machine you work on.**

Chat with any provider, let models work in your projects, and run Claude Code, Codex or OpenCode side by side, on your computer, on a server over SSH or in a container. A small background server does the work, so replies carry on when you switch threads or close the window.

Free and open source, for macOS and Linux. No browser engine inside, no account with us, no telemetry.

![A coding agent at work with three subagents, each with a card that says what it does](docs/pictures/subagents.png)

| It asks before something changes | See what you use |
|---|---|
| ![A question before a file is changed, with the change itself](docs/pictures/question.png) | ![A page with costs, tokens and a chart by day](docs/pictures/reports.png) |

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

On macOS and Linux, in a terminal:

```sh
curl -fsSL https://github.com/bloodyharness/bloodyharness/releases/latest/download/install.sh | sh
```

[The script](install.sh) downloads the newest release for your system, checks it and installs it for you, without administrator rights. Run it again to update. Your threads and settings stay.

| System | Where it goes |
|---|---|
| macOS | `/Applications`, or `~/Applications` if you can't write there |
| Linux | `~/.local/share/bloodyharness`, with a menu entry and the command `~/.local/bin/bloodyharness` |

**By hand:** take the file for your system from the [releases page](https://github.com/bloodyharness/bloodyharness/releases). On a Mac, the first start is then stopped, because we don't pay for Apple's check. Go to **System Settings > Privacy & Security** and click **Open Anyway**.

**To remove it:**

```sh
curl -fsSL https://github.com/bloodyharness/bloodyharness/releases/latest/download/uninstall.sh | sh
```

[This script](uninstall.sh) stops the server and removes the app from the places above. Close the app first. Your threads, settings and keys stay in `~/.bloodyharness/`, and the script says how to delete them. Servers on other machines stay, too.

## Build it yourself

You need [Blood](https://github.com/anomalyco/blood) 0.0.28.

**macOS**, with Xcode's command line tools:

```sh
scripts/build-app.sh
open build/BloodyHarness.app
```

**Linux**, with a Vulkan driver and `curl`:

```sh
scripts/app-on-linux.sh
build/BloodyHarness/bloodyharness
```

The script says what is missing before it builds, and fetches the one library that draws the window.
If Clang 19 or newer isn't on `PATH`, set `BLOOD_CLANG` to its absolute path. When staging the downloaded wgpu-native headers, the script also makes a user-local Clang's built-in headers available to Blood in the same temporary mount.

What you build runs beside an installed app without touching it: as long as it lies in `build/`, its threads and settings are in `.bloodyharness/` of the source folder. To make it your everyday app, commit your changes and run:

```sh
scripts/install-dev.sh
```

It runs every check, builds the app and puts it where [the install script](#install) does, in place of the one there. `scripts/install-dev.sh unchecked` leaves out the checks. The installed app uses your threads and settings in `~/.bloodyharness/`, and an older version may not understand all that a newer one has written there.

To look around first, with pretend accounts and replies, add `--demo`:

```sh
build/bloodyharness --demo
```

## Your data

Your threads and settings are plain files in `~/.bloodyharness/`, on your computer or on the machine where a thread runs. Messages go straight to the provider or agent you choose, and nothing goes to us. The app can also look up model prices and new versions of your coding agents in public lists, which you control in Settings. When you install our server on a remote machine or in a container, the app gets it from our releases on GitHub.

- **Keys** are kept in a file that only your user can read, or come from environment variables. [Details](docs/decisions/0003-api-keys-in-a-file.md).
- **Connections** are encrypted by the `curl` of your system, so they get its security updates and use its certificates. [Why](docs/decisions/0014-system-curl.md).
- **Commands** that a model runs have your user's rights. By default the app asks first.

## Use the server without the app

`bloodyharness-server connect` accepts one JSON command per line and starts the server if needed, so you can build on it. See `build/bloodyharness-server --help` and [client and server](docs/architecture/client-server.md).

## Work on it

Start at [docs/README.md](docs/README.md). To build only the programs and keep their data in this folder:

```sh
scripts/build.sh
build/bloodyharness
```

- [How to contribute](CONTRIBUTING.md), and [what changed](CHANGELOG.md). Problems that could harm people: [SECURITY.md](SECURITY.md).
- Run `blood check` and `blood test` after every change, and `scripts/check.sh` before merging.
- [The mock OpenAI server](docs/reference/mock-openai.md) lets you try the whole app without a real key or a bill.
- `build/latest/start.command` starts the latest version that passed every check, once `scripts/update-latest.sh` has made it. See [what to test by hand](docs/testing-by-hand.md).

## Licence

[MIT](LICENSE)
