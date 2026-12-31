# Blood capabilities

What Blood offers for this project. Checked against Blood 0.0.23 on 2026-12-26 and upgraded to 0.0.25 on 2026-12-28 with no API changes. Upgraded to 0.0.26 and then 0.0.28 on 2026-12-31.

Blood 0.0.26 rejects the 0.0.25 workspace pin. Keep `workspace.blood`, `package.lock` and the verified installer in `scripts/install-blood.sh` in step. In 0.0.26, field selections live in `ui.doc`, window sizes in `ui`, RGB colours in `vt` and packed colours in `ui.tokens`. The input test driver enqueues commands and calls `after_on` to process pending messages before drawing.

Since 0.0.27 each `Grant` in `workspace.blood` names its `source`, which 0.0.26 refuses, so change it together with the version. For 0.0.28 `json.Read` had to change too, because `std.Json` names [another place](../architecture/json.md) for some mistakes in an enum. To upgrade, set `toolchain`, run `blood pkg update`, and put the checksum of the new version's installer into `scripts/install-blood.sh`.

"In source" means we read it in the package or its docs but haven't run it.

| Need | Use | Evidence |
|---|---|---|
| Window and widgets | `ui`, `ui.app.Runner` | In source: scroll, text field, multi-line editor, virtual list |
| Repeating UI timer | `Shell.every` in `ui.app` | In source |
| HTTPS | `http.Client.Host` | **Tested** on macOS: unauthenticated requests got 401 from OpenAI and Anthropic, 403 from Google, 200 from OpenRouter. Azure, Microsoft sign-in, Google Cloud and Amazon Bedrock hosts also answered |
| Streaming replies | `http.HttpStream`, `http.SseParser` | **Tested** on macOS over plain HTTP. Cancelling with `next_sse_with_cancel` is in source |
| Many streams at once | `scope` + `fork`, one `http.HttpStream` each | **Tested** on macOS: 40 at once, all events received. `par_map` allows only one per core |
| HTTP server | `http.serve`, `@derive(http.Api)` | **Tested** on macOS: 0.7 MB program, about 2 MB of memory |
| Unix socket server and client | `std.sys.Unix`, `std.sys.Net.recv` and `send` | **Tested** on macOS: 0.5 MB program, under 2 MB of memory |
| Detached process | `std.sys.spawn_io`, `IoChild.detach`, `SPAWN_SETSID` | In source |
| JSON | `std.json`, `@derive(std.Json)` | **Tested**: malformed input is an ordinary error, not a crash |
| Atomic file writes | `std.sys.AtomicFile` | In source |
| File locks | `std.sys.Fs.with_lock`, `std.os.flock` | In source |
| Home folder | `std.sys.home_dir` | In source |
| Credentials | `ui.desktop.CredentialHost` | In source: macOS Keychain only, `Unsupported` on Linux |
| Browser interface | `ui.web`: Blood code as WebAssembly plus JavaScript modules | In source. It has no networking of its own, so the page's JavaScript must connect and pass messages in |
| WebSocket | `http.WsMessage` and related types | In source |
| Markdown | `md.EventStream` | In source |
| Test doubles | `http.Client.Stub`, `std.sys.MemFs`, `ui.FakeShell` | In source. The stub covers `http.Client`, not `HttpStream` |

## Limits

- One file with an error blocks `blood check` and `blood test` for the whole workspace, even when you name another package. Tested. Running several checks at the same time is fine.
- A workspace member can't be a symbolic link.
- Building Linux programs on a Mac needs Linux system files to link against. With musl's files the server [builds for x86-64](experiments.md#building-the-linux-server-on-a-mac), but hasn't been run there. ARM doesn't link yet.
- A runtime trap ends the whole process, including every request a server is handling.
- `http.Tls` can't be shared between tasks. Provide it inside each one.
- TLS is version 1.3 only, pre-alpha and unaudited.
- Building the UI on Linux needs Clang 19+, a Vulkan driver, `wgpu-native` v29, and dev packages for Wayland, XCB, xkbcommon, FreeType, HarfBuzz and Fontconfig. `scripts/app-on-linux.sh` looks for them. Without them the build succeeds, and the app can't open a window. macOS needs Xcode Command Line Tools 16.3+.
- Blood compiles fetched packages' C with `-fno-gnu-inline-asm`, while `pkg/ui`'s `linux/shell_linux.c` uses `__asm__` to declare its optional ELF `.deplibs`. `scripts/clang-on-linux` (set as `BLOOD_CC` by `scripts/build.sh` and `scripts/check.sh`, on Linux only) drops that one flag; `c_flags` can't re-enable it because `-fgnu-inline-asm` isn't on Blood's allowlist.
- On Linux, the desktop app needs `wgpu-native` v29 (`include/webgpu/*.h` and `lib/libwgpu_native.so`) plus a Vulkan driver. Either install it in `/usr/local` or unpack the release in `$HOME/.local/wgpu-native` (or set `WGPU_PREFIX`); `scripts/build.sh` then bind-mounts its `include/` over `/usr/local/include` in a user namespace during the build (Ubuntu 24.04 lets only root do that, so there it prints the `sudo cp` to run once), and `scripts/clang-on-linux` adds its `lib/` to the link and runtime search paths.
- On Linux the UI has no input method under Wayland and no screen reader support.
- **With Wayland, `ui` draws no title bar.** It asks the desktop to, and GNOME doesn't do that for anyone. So on GNOME our window takes X11, see [Linux](../phases/linux.md#what-we-know).
- **Our app chooses a font for each script itself** on Linux, because of the next point. See `packages/app/scripts.blood`. Not for right-to-left scripts, the terminal and the one-line fields of `ui`. A new font counts after a restart. Coloured emoji would need changes in `ui`: `raster()` and the atlas in `linux/text_linux.c`, and the shader in `linux/wgpu_linux.c`. The outline font Noto Emoji works.
- **When a ring is shown** we decide with `scene.eph.pointer_focus` and `grip_serial`, which `ui` doesn't document. Look at them when `ui` is updated.
- **On Linux, a character that the font lacks comes from one other font at most**: DejaVu Sans if it is installed, or else Noto Sans. `ui` looks no further, whatever is installed. What neither has becomes an empty box, such as Chinese, and arrows or ticks where only Noto Sans is there. Coloured emoji are never drawn. So our own signs are icons, and a Linux package should ask for `fonts-dejavu-core`. A user can choose a font that has their script in Settings > Appearance. Read in `text_linux.c` of `ui` 0.0.22, not tried. A real solution has to be made there: ask Fontconfig for a font that has the character, and measure with the same one in `wgpu_linux.c`. macOS does this by itself.

## Look things up

`blood guide list` shows all topics. `blood guide packages` lists the packages, and `blood guide ui` covers the UI.

## Wishes for Blood

What only a change in Blood itself can solve. Seen with Blood 0.0.22.

- **Fonts on Linux (`ui`):** a character that the chosen font lacks is looked up in one other font only: DejaVu Sans if it is installed, otherwise Noto Sans. What that one lacks is an empty box, and coloured emoji aren't drawn. Read in `text_linux.c`, not tried. Wished: ask Fontconfig for a font that has the character, for drawing and for measuring. Until then our own signs are icons and never characters, and `fonts-dejavu-core` helps with the signs in replies and terminals.
- **The cache:** Blood empties its cache at about 10 GB and takes fetched packages with it, so a build can fail with "cannot read safe package tree". `blood pkg fetch` brings them back. Wished: leave packages that a lock file names.
- **Long paths of packages in a program:** every place that can crash is in it as text, and those in Blood's own packages begin with `.blood/pkgs/` and 64 characters. In our server for Linux (Intel, 9.4 MB) that is 3,936 of 9,549 places. The same server with those packages under short paths had 278,784 bytes less (2026-12-27). Wished: the name of the package instead, as in `vt/ops.blood:3889`.
- **Parts of `vt` that we don't use:** the server only keeps the screens of terminals. Pictures (kitty) are in it although we set their limit to 0, with about 249,000 bytes, and so is the compression of what has scrolled away, with about 196,000. Both numbers are computed from what refers to what, not built. Wished: a way to leave each of them out.
- **Named pipes on macOS (`std.sys.Poll`):** the end of a named pipe wakes nobody. We look again soon after something has arrived, and then less and less often.
- **Waiting for a program and for something else at once:** std can't do it with an `IoChild`, so `packages/client` lets `ssh` write into a named pipe.
- **Tests of a tree that `blood check` refuses:** at 3081e8e, `blood check` refuses one function of `packages/app` after 17 seconds (`view_escapes` in `State.is_place_settled`). `blood test packages/app packages/client packages/protocol packages/store --skip-tag alone --skip-tag explore` on the same tree was still compiling after 47 minutes, with a full core and no output. With `packages/client` or `packages/protocol` alone it was done in under a minute. Wished: the same refusal at once.
