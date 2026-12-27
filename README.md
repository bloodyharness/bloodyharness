# bloodyharness

A native app for chatting with AI models, written in [Blood](docs/reference/blood-capabilities.md). A small background server does the work, so replies carry on when you switch threads or close the window.

**Status:** early. It works on macOS with stand-in providers. Real provider accounts and Linux haven't been tried yet.

## Run it

You need Blood 0.0.23. On Linux, the desktop app also needs a Vulkan driver and `wgpu-native` v29: unpack [the Linux x86_64 release](https://github.com/gfx-rs/wgpu-native/releases/tag/v29.0.1.1) into `$HOME/.local/wgpu-native` (so it has `include/webgpu/` and `lib/libwgpu_native.so`), or install those into `/usr/local`.

```sh
scripts/build.sh
BLOODYHARNESS_DEV=1 build/bloodyharness
```

With `BLOODYHARNESS_DEV=1`, everything is kept in `.bloodyharness/` in the current folder. Without it, `~/.bloodyharness/` is used.

To try the interface with pretend accounts and replies, without a server:

```sh
build/bloodyharness --demo
```

To try the whole app, server included, without a real key or a bill, connect it to [the mock OpenAI server](docs/reference/mock-openai.md).

API keys are stored unencrypted in `secrets.json`, in a file only you can read. See [why](docs/decisions/0003-api-keys-in-a-file.md).

## Test it by hand

`build/latest/` holds the latest version that passed every check. Builders never write to it, so it keeps working while the code changes.

```sh
build/latest/start.command
```

It runs beside the mock OpenAI server, with two mock accounts ready to use. Accounts and threads are kept in `.bloodyharness/`, also after an update. See [what to test](docs/testing-by-hand.md). `scripts/update-latest.sh` replaces it, only from `main` and only if every check passes.

## Use the server without the app

```sh
build/bloodyharness-server --help
```

`bloodyharness-server connect` accepts one JSON command per line and starts the server if needed. If it can't, it prints a reason and ends with status 1. See [client and server](docs/architecture/client-server.md).

## Work on it

Start at [docs/README.md](docs/README.md). Run `blood check` and `blood test` after every change, and `scripts/check.sh` before merging. It also builds both programs and tests the real server, in about a minute.
