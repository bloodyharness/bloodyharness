# Experiments for phases 2 and 3

Small throwaway tests, run on 2026-12-25 on an Apple Silicon Mac with Blood 0.0.22 and OpenSSH 10.2. The server was built from `main` at `0fa1f90`. The code wasn't kept.

## The bridge over real SSH

Three temporary SSH servers on this Mac, reachable only from it, with temporary keys and a separate home folder. So this proves the path works, but says nothing about real network delay, and nothing about Linux.

| Test | Result |
|---|---|
| `connect` and hello, with 0, 1 and 2 jumps (`-J`) | Works. 255, 417 and 387 ms, one try each |
| A command and its answer after that | 1 to 2.5 ms |
| Install by sending the program over standard input, through 2 jumps | Works. 1.3 s for 2.6 MB, which also starts it once with `--version` |
| A login script that prints text first | The text arrives before our JSON. Skipping lines until hello is answered works |
| Killing `ssh` | The server kept running and still had the new thread |
| A frozen connection, with `ServerAliveInterval=2` and `ServerAliveCountMax=2` | `ssh` gave up after 5.4 s with exit status 255 |
| An unknown host, with `BatchMode=yes` | Exit status 255 and "Host key verification failed." No question asked |
| A missing server program | Exit status 127 |
| A host named `-oProxyCommand=...`, after `--` | Refused by `ssh`. Nothing ran |

`-o` options apply to the last machine only, not to the jumps, according to `man ssh`.

## Building the Linux server on a Mac

It works for x86-64, which our notes said was impossible. It needs three things: `BLOOD_MUSL_SYSROOT` pointing at musl's files, LLVM's `ld.lld` on the `PATH`, and GCC's small support files. We used Alpine's `musl-dev` and `gcc` packages and the `ld.lld` that comes with Rust.

- **x86-64:** built, 2.9 MB, statically linked. We used an empty `libgcc.a`, because Alpine's package has none. **Not run on Linux.**
- **ARM 64-bit:** failed. It needs a real `libgcc.a` or LLVM's equivalent, for `__floatsitf`. We didn't look further.

A real build should use pinned, checked files. This test didn't.

## Files and commands

| Test | Result |
|---|---|
| Resolve a path with `Fs.resolve`, then check that it is under the project | Refused `..`, `/etc/passwd`, a neighbour called `proj-evil`, and links to files, folders and missing files outside. Allowed links that stay inside, and new files |
| Different upper and lower case on a Mac | `A.TXT` resolves as `A.TXT` although the file is `a.txt`. Compare files by ID, not by name |
| Stopping a command and everything it started, with `own_group: true` and `IoChild.abort` | **Not reliable.** Out of 60 processes, 11 survived when stopped right away and 1 when stopped after half a second |
| A command that starts its own session with `setsid` | It survives |
| `sandbox-exec` on macOS | Blocked writing outside a folder and connecting to a local web server. Apple marks it as deprecated |
| `regex` package | `(a+)+$` on 65 KB finished in well under a second. Backreferences are refused. Adds 0.7 MB to a small program |
| `walk` package | From its source: follows `.gitignore` and skips hidden files by default. Not run |

## JSON for message parts

An enum with fields inside a struct survives encoding and decoding with `@derive(std.Json)`. An unknown variant fails the whole message, not just that part. So **adding a variant that the server sends is a breaking change** and must raise the protocol version.
