# Blood patterns that worked

Lessons from the prototypes, for anyone writing code here. Tested on macOS with Blood 0.0.22.

## Language

- No plain type aliases, and no ranges in `match` patterns: use a guard.
- `test` is a keyword, so it can't be a function name.
- Don't derive `Clone`. Types that aren't linear get it automatically.
- A closure that takes ownership is written `{ move e => ... }`.
- A `layer` can hold `let state = std.sync.Shared.new_mutex(...)`, but `defer` in a layer accepts only simple, non-generic calls.
- Callbacks passed to a service can't be stored, only called. A closure can't name the errors it fails with, so return a `Result` from it.
- A closure can't be stored in a `let`. Write a `priv fn`.
- A name bound by a pattern can't be `mut`. To change what an enum holds, take it out with `std.mem.replace` and put it back, as `Part.add_text` in `packages/protocol/types.blood` does. That copies nothing.
- `if` and `match` that give `.None` or another short variant need a written type: `let x: Option<str> = ...`.
- `view.clone()` is still a view. Use `.to_owned()`.
- `impl std.Show for T` by hand hides secrets from logs, and works beside a derived `std.Json`. See `Secret` in `packages/protocol/types.blood`.
- Every package needs at least one `.blood` source file.
- A list comprehension takes one `for`. For two, write a loop.
- A list that mixes `'a'` and `0u8` needs a written type, and its first element decides: `[73u8, 69]`.
- A new dependency from Blood's own packages needs its entry in `package.lock`. `blood check` doesn't miss it, but `blood test` refuses to run.

## JSON

`@derive(std.Json)` ignores unknown fields and uses struct defaults for missing ones. An unknown enum value or wrong type fails with `std.json.Bad`, which names the field. `None` is written as `null`.

## Tasks

- Many blocking tasks at once: `scope` + `fork`. `par_map` runs only one per core.
- A forked task must be joined. For a changing number of tasks, keep them in a list and join them all before the scope ends:

```blood
let tasks = Vec.new_linear<std.tasks.Task<(), std.tasks.NoError>>()
tasks.push_linear(fork { work() })
for t in move tasks { std.tasks.Task.join_ok(move t) }
```

- A long-running server must also remove finished tasks from that list, or it grows forever.
- A fork can't take ownership of an outer value such as a socket. Send it through a `Channel` and receive it inside the fork.
- `http.Tls` can't be shared, so provide it inside each task. `std.sys.Net`, `Clock` and shared state can be used across tasks.
- `IoChild` commands stop when their scope is cancelled. To honour a token from outside, cancel an inner scope from a small watcher task. See `live_sign_in` in `packages/providers/live.blood`.
- Shared state: `std.sync.Shared.new_mutex(value)`, then `std.sync.Shared.with_mutex(s, { mut v => ... })`. Never do I/O inside.

- `priv` methods are private to their file, but `priv` free functions are visible across the package.
- Inside `fork { }`, call a named function instead of using closures such as `mutex.with`.
- A test that forks needs `defer Task.cancel(move t)`, or `?` and `assert` won't compile.

## Layers

- A wrapper layer can forward everything it doesn't change with `..`, which is handy for faulty stand-ins.

- A layer for a `shareable` service can't need `std.sys.Env`, because `Env` isn't shareable. Pass in `std.sys.Env.snapshot()` when creating the layer.
- A layer's `let` needs a written type. A layer can use `fails`, with `let x: T = f()?`.
- A `linear` struct can't be state in a shareable layer. Hold the `Shared` directly.
- For a lock held during I/O, use a `Semaphore` with one permit: `acquire(1)`, then `defer release(1)`.

- To lend something to a `fork`, use a plain struct. A `linear` struct can't be lent, though a plain one may have linear fields.
- Put `defer { stop; join }` straight after a `fork`, or every `?` below it is refused.
- `match` and `is` can't change what an enum or `Option` holds, and a closure can't take ownership of an outer value. Use `std.mem.replace`.

## Tests

- In an `@inline` helper that takes a body, clean up in `defer`. Otherwise `?` in the body is refused with `linear_not_consumed`. See `with_server` in `packages/mock_openai/server.blood`.
- A failed `assert` or a timeout ends the test's process at once, and `defer` doesn't run. To clean up for certain, use a separate process that waits for a pipe to close. See `packages/e2e/home.blood`.
- `@tag("x")` with `--tag` and `--skip-tag`, and `@skip("reason")`, both work.
- A program started with `env: .None` inherits the test's environment. Replace it, or the test may use the real `~/.bloodyharness`.
- Run `blood lint` on tests too: an unused variable there can mean the test checks nothing.
- `BLOOD_NO_VERDICT_CACHE=1 blood test` really runs every test again.
- **Up to 512 tests in a package make one test program. From the 513th on, each folder makes a program of its own,** also of at most 512. Each program of the app costs 14 to 25 s, even if nothing changed. So the app's tests lie in two folders only: `packages/app` and `packages/app/tests`. Put new ones there, not beside the code in a subfolder. `scripts/check.sh` says so if one is elsewhere.
- To see where the time of a test run goes, add `--self-profile`. `emit` with `cohort:app (17 tests direct)` is one test program. `--self-profile-trace FILE` has all of them in order. `scripts/check.sh` keeps those of its last run in `build/tests.trace` and `build/e2e.trace`, and says how long each part took.
- **Test runs in one store wait for each other,** also when they test different packages. Runs with a store each (`--db FOLDER`) go side by side. On a Mac, `cp -Rc` makes a copy that takes no space. `scripts/check.sh` does that for the end-to-end tests. Builds don't wait.
- A store grows by some hundred MB with each change of a large package, and nothing empties it by itself. With 0.0.25, the store of each folder is in `~/.cache/blood/v1/ws/`, where `origin` names the folder, and `blood cache prune` empties what is old. A `.blood/` in the project is ignored.
- Tests of one program run at the same time, on all cores. A slow test with a loop over sizes or states is quicker as one test for each.
- A helper that takes a closure and needs `Tasks` counts as parallel, so its closure can't use `assert` or `http.Tls` unless the helper is `@inline`.
- Test a package by its path: `blood test packages/protocol`. `blood test protocol` ran for over four minutes without a result.
- Close a temp folder with `defer std.r#test.TempDir.close(move d)?` straight after creating it.
- To test two real processes, a test can start itself again with `std.sys.Process.self_path()`, the same arguments and a marker environment variable. See `packages/store/store_tests.blood`.

## Untrusted data

- `Value.get_view`, `at_view` and the `as_*` functions return `.None` instead of trapping.
- `Vec` has `contains`, but a slice `[T]` doesn't.
- `"$e"` on a derived enum includes the type name, such as `ErrorKind.BadKey`. Don't show it to people.

## Running a command

- `own_group: true` with `IoChild.abort` doesn't end everything a command started. On macOS, a process that is being started at that moment survives. Use `run_command` in `packages/tools`, which looks again until nothing is left.
- `std.sys.peek_child_exit` takes a paused child for an ended one on macOS.
- An `extern service` can't be replaced by a stand-in. Put an ordinary service in front of it.
- `std.sys.Env` can't be used inside a shareable service. Pass its values to the layer.
- In a cancelled scope every read is refused, so stop work that must still clean up with a `CancelToken`.
- A library can't provide its own `extern service`. It stays in `needs` up to `main` or the test.
- `regex` still allows very slow patterns, and `diff` has no time limit. Limit what goes in.
Use `std.sys.spawn_io` with `own_group: true` and a timeout on the command, limit how much output you read, and call `IoChild.abort` on failure. See `packages/providers/sign_in.blood`.

## Sockets

- `std.sys.Unix.listen_with_mode(path, 64, 0o600)`, `accept` and `connect`; then `std.sys.Net.recv`, `send`, `readable`, `shutdown_write` and `close`.
- For a loop over many sockets, use `std.sys.Poll`, with `Poller.waker` so other tasks can wake it. After a full send, look for more output before waiting, or a slow client stalls. See `packages/server/serve.blood`.
- `listen_with_mode` needs 14 spare bytes of path length, because it creates the socket in a temporary subfolder first.
- To stop a task blocked in `recv`, call `shutdown_write` so the other side closes.
- On macOS an accepted socket inherits the listener's non-blocking mode.
- Scripts in tests that work on Linux can fail on macOS: `head -c 5` takes more from a pipe than it passes on (use `dd bs=1 count=5`), `bash -l` replaces `PS1`, and Apple's own programs hide their environment, even as a copy (build a small one with `cc`).

## Starting a detached process

Use `std.sys.spawn_io` with `detached: true` and all streams `.Null`, then `std.sys.IoChild.detach`. On failure it returns the child, which must be ended with `IoChild.abort`. A detached child stays a zombie while its parent lives, so keep it, call `try_wait`, and detach only at the end. See `packages/client/dial.blood`.

## Window

`ui.app.Runner.next(mut state, shell, draw, update)` in a `while` loop. Declare the window and `sh.every("name", std.time.millis(33), .Tick)` in `shell`, and drain a channel with `try_recv` in `update`. Turns stayed at about 33 ms while replies streamed.

- `ui`'s own multi-line editor draws only on desktop and takes no input by itself. Ours is built on `v.on_input`, `ui.edit_key` and `ui.edit_step`.
- An app can't set the position of `v.scroll`. To stay at the bottom, use `v.list` with your own `ui.ListAt`.
- The wheel goes only to the topmost control under the pointer that has an `on_input`. If that answers `.Pass`, a `v.scroll` around it still gets the wheel, but the `on_input` of a list of our own doesn't. So a control in such a list has no `on_input`, or answers `.Wheel` with the list's message (`Transcript.roll`, `Laid.roll`, `QueueLayout.roll`). `v.on_click` alone is enough for the keyboard and its ring. `packages/app/tests/wheel_tests.blood` turns the wheel over every control of the main lists.
- A text area takes the wheel only while it has the keyboard and more lines than fit (`Input.roll`), and leaves it to the page at its ends.
- Focusing an ID that doesn't exist does nothing and gives no error. The top container's ID is `ui.key("its-name")`.
- `Scene.input_with` and `dispatch_with` refuse an update that needs a service. `packages/app/screen_tests.blood` shows what to do instead.
- `Runner.open_headless` with `with_window` and `sh.screenshot(path)` makes PNGs without touching the screen. Render every new screen and look at it, in dark and light.
- `cmds.focus` on something that first appears in the same update works only for real buttons and fields, not for a clickable `v.col`.
- Tab never scrolls and skips controls that are off screen. `packages/app/settings` scrolls to them itself.
- Text fields can't hide what is typed. For keys, draw a field of dots instead. See `packages/app/settings/key_field.blood`.
- `v.on_key` belongs to the last closed node, so call it right after the control.
- `v.measure_text` gives a stand-in width until the real one is known. `packages/app/fonts.blood` recognises it by its value, so check that after upgrading Blood.
- Never wait for a real width before doing something: many code fonts are exactly as wide as the stand-in, and `ui` then draws no second time. Use the first width and correct it when it changes.
- A click handler doesn't know where its control is. Keep the control's ID in the state, and let the platform answer with `Scene.rect_of` after the turn, before the next frame (`place_menu` in `packages/desktop/desktop.blood`). `on_input` gives a rectangle too, but not for a screen reader's press.
- A `v.list` cuts off what reaches out of it, overlays too. Draw a tip for something in a list beside the list, as `draw_message_tip` does.
- `ui`'s `Drift.Breathe` draws at the display's full rate. For a slow pulse, compute it from `now_ms` in the draws that `Tick` causes anyway (`pulse` in `packages/app/draw_sidebar.blood`).
- `text_box` ignores a background colour. Wrap it in a stack.
- In tests, `Scene.step_with` doesn't draw again after a direct change of state unless you call `scene.invalidate()`.
- `Win.tick` in our app tests handles the turn with a draw that has a cache of its own. If nothing changed after that, the window's cache learns nothing, and messages that follow from drawing (`Cache.take_msgs`) never come. Call `w.pass(mut a, 0)` after it.
- A `Ruler` guesses the width of characters it hasn't met, such as “ and ”. Call `learn` before `fit` or `width` on words from outside, or they are cut too early.
- `paint_rect` must come before the children of a node.
- Text that ends in a space can be shortened with "…" although its words fit. Leave that space out.
- `read_stdout_some` waits. To look whether something is there, use `read_stdout_within` with a tiny time.
- `ui` has no way to change its own text fields from outside. Our menu in them gives the field the keyboard and presses the shortcut (`packages/desktop/fields.blood`).
- Colours mix as light does. A dark cover with 0.94 still lets a white page show clearly, and 0.985 hides it.

## `--lto full` builds everything again

With `--lto full`, Blood 0.0.22 doesn't reuse unchanged parts, so a small change costs nearly a full build. For our server on Apple Silicon that was 44 s instead of 14 s (one sample each).

`BLOOD_CC` must name a program whose name begins with `clang`, or `--lto` is refused.
