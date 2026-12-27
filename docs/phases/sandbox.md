# A sandbox for commands

Status: an experiment on macOS, 2026-12-27. **Nothing is built.** Tried on macOS 26 (Darwin 25.5) with `sandbox-exec`, in temporary folders with a home of their own. What wasn't tried says so.

## In short

- **It works on macOS and costs about 9 ms for each command.** Writing only in the project, not reading our own folder and not reaching our server's socket all held.
- **Git, C, Rust, Python and npm work** with a few folders more. **Programs that lock themselves in don't:** Swift's package manager, and Codex's own sandbox.
- **It doesn't keep secrets by itself.** With the network open, a command can still read your files and send them away. So a mode without questions is only much safer with the network closed too.
- **Our advice:** build it for our own command tool first, as a setting that is off at first, with the network as a second choice. Leave harnesses to their own sandboxes.

## What it would protect

Today a command that you allow [can do anything you can](phase-3.md#security). Three things matter most, in this order:

1. Our own folder: a command could read your API keys, or change the settings and give itself permissions.
2. Our server's socket: a command could answer the questions in your place. Today that is refused by [who the caller is](harnesses.md#the-server), which is a hurdle and not a boundary.
3. Everything outside of the project: your other files, and files that run by themselves later, such as `~/.zshrc`.

## What is possible

| | macOS | Linux |
|---|---|---|
| Means | `sandbox-exec` with a profile, or `sandbox_init` from C, which our [PDF helper](files-and-terminal.md#pdf-the-design) uses already | `bwrap`, or Landlock from C. Not tried |
| State | Marked as deprecated for years, and still what Codex and Claude's [sandbox-runtime](https://github.com/anthropic-experimental/sandbox-runtime) use | Kept up. `bwrap` may be missing, and some systems forbid it |
| Counts for | The command and all it starts, also what goes on in the background | The same |
| Can be left | No, and not widened from inside | No |
| Speaks of | Paths, names of system services, addresses | `bwrap`: folders and the whole network. Landlock: folders, and TCP ports |

If Apple takes it away, commands must fail with a clear sentence and never run without it silently.

## What we tried

**The profile.** Everything is allowed, except writing outside of a few places, and anything to do with our folder:

```
(version 1)
(allow default)
(deny file-write*)
(allow file-write* (subpath PROJECT) (subpath TMP) (subpath SYSTEM_TMP) (subpath SYSTEM_CACHE)
  (literal "/dev/null") (literal "/dev/zero") (literal "/dev/tty") (literal "/dev/ptmx")
  (regex #"^/dev/ttys[0-9]+$") (literal "/dev/dtracehelper") (subpath "/dev/fd"))
(deny file-read* file-write* (subpath OURS))
(deny network-outbound (subpath OURS))
(deny lsopen) (deny appleevent-send)
(allow process-exec* (literal "/bin/ps") (with no-sandbox))
```

`SYSTEM_TMP` and `SYSTEM_CACHE` are what `getconf DARWIN_USER_TEMP_DIR` and `DARWIN_USER_CACHE_DIR` say. Many programs use them whatever `TMPDIR` says.

### What it stops

| Attempt | Result |
|---|---|
| Write outside, directly or through a link in the project | Refused |
| Read our folder, or move it into the project | Refused |
| Make a hard link in the project to a file outside | Refused |
| **Write through a hard link that was there before** | **Goes through.** The lock goes by the path. Some tools link files of a cache into projects, such as pnpm |
| Connect to a socket in our folder | Refused, but **only with the rule for the network.** Not being allowed to read the folder isn't enough |
| Have `launchd` run something outside | Refused by `launchd` itself, also without a rule of ours |
| Open an app that then runs outside | Not known. `open` failed with this trial's app outside of the sandbox as well. With the rules `lsopen` and `appleevent-send` it failed with another error, so they do something. Whether they are enough has to be tried |
| `sudo` | Refused: programs that change the user can't be started at all |
| Send a signal to a program outside | Goes through. A rule for signals wasn't tried |
| Read `~/.ssh` | Goes through, unless there is a rule for it. With one it is refused |

### A trap for later

A command in the sandbox can write something that you run afterwards, outside of it. We changed `core.pager` in the project's `.git/config`, and the next `git log` outside ran our program.

So `.git/hooks` and `.git/config` should be closed as well. Two things came up:

- Closing the files isn't enough: `.git` could be renamed, changed and put back. It took one more rule against renaming `.git`.
- `git commit`, `switch` and `clone` still work. **`git remote add` doesn't,** and neither does whatever else writes the configuration, such as tracking a new branch.

The rest of the trap stays open: a build script, a test or `package.json` that you run yourself later. A sandbox can't tell these from the work that you asked for.

### What it breaks

| Tool | Result |
|---|---|
| Git | Works. Apple's `git` and `cc` complain about a cache on each call, until the system's temporary folder is allowed |
| `cc`, `codesign`, Python with `venv`, `pip list`, `brew list` | Work |
| `cargo build`, without dependencies | Works. Those from the network go to `~/.cargo`, which would have to be allowed (not tried) |
| npm | Fails: it must write in `~/.npm`. Works with that folder allowed, or with `npm_config_cache` in the temporary folder. **It then says that you should run `sudo chown`,** which is bad advice for a model to get |
| Swift packages | `swift build` locks itself in, which can't be done twice: "sandbox_apply: Operation not permitted". Works with `--disable-sandbox` and the system's two folders |
| `ps` | Can't be started, since it belongs to root and changes the user. The last rule of the profile lets it out, which is harmless |
| Installing with Homebrew or `npm install -g` | Must write outside. Not tried, and should need a yes |
| Docker | Not tried. Its socket leads out of any sandbox, so it would have to be closed |

**The network,** three ways that all worked with a server on this computer:

- **Open.**
- **This computer only:** a local server and tests that listen work. Names can't be looked up, and an address outside fails after 3 ms.
- **None.** Local servers can't be reached either, so many tests fail.

"Only these addresses", such as npm's and GitHub's, can't be written in a profile. Claude's sandbox-runtime does it with a proxy of its own that all programs must use, and lists many that need special care. That is a project of its own.

### What it costs

Median of 200 starts of `/usr/bin/true`, three rounds, on a busy Mac:

| | Median | 95% are below |
|---|---|---|
| Alone | 2.0 to 2.6 ms | 4.2 to 4.3 ms |
| In the sandbox | 10.3 to 12.1 ms | 16 to 21 ms |

30 times `git status`: 27 ms each alone and 71 ms in the sandbox. That includes the shell script around it, so it is too high. Writing and removing 3,000 small files wasn't slower: the differences were smaller than the noise.

`sandbox_init` from our own small helper would save starting one more program. Not measured.

### How a refusal looks

The command only sees "Operation not permitted". A model may then try the same in other ways, or give up. The system's log names the program and the path (`file-write-create /path`), but reading it is slow, mixes in other programs, and may need rights on some Macs. So the result of a command that failed should get one sentence of ours: "This ran in a sandbox that can only write in the project. Ask the user if it has to run outside."

## Harnesses and their sandboxes

**We don't put a harness into ours.**

- Codex starts `sandbox-exec` for its commands. Inside of ours, that failed: "sandbox_apply: Operation not permitted". Either it runs nothing, or its own has to be switched off, and with it what the user has set there.
- Claude Code can use the same means, so the same is to be expected. Not tried.
- A harness needs its login, its own folder and the network, so little would be left of the sandbox.

What we can do for them: show which sandbox a harness uses, as the modes of Codex already do, and say plainly when one has none. For a harness without questions and without a sandbox, such as Pi, ours could be the only one. That needs a trial of its own.

If a model calls `codex` or `swift build` with our command tool, it meets the same error. The sentence above covers that.

## With our permission modes

A mode says **whether to ask**. The sandbox says **what a command can do** once it runs. So it is a setting beside the modes, for all projects, one project or a thread, and never changed by itself.

| Commands can write | |
|---|---|
| Anywhere | As today. The default at first |
| In the project | The profile above |

| Commands can reach | |
|---|---|
| The network | |
| This computer only | |
| Nothing | |

**What changes in each mode**, if the sandbox is on:

| Mode | Then |
|---|---|
| Ask | Asks as before, and the question says "in the sandbox". A second button, "Run outside", runs this one without it |
| Allow edits | The same |
| Never asks | Commands run in the sandbox without a question. What fails there stays failed: **nothing gets out by itself**, or the sandbox would be worth nothing |
| Custom | The rule for commands gets one more answer: "Allow in the sandbox, ask outside". This is the most useful one: tests and builds go on by themselves, and a question comes only for the rest |

- "Run outside" is a question for the user. The model can ask for it with a reason, and the question shows the whole command as today.
- A list of commands that are always allowed means "in the sandbox" there. For "outside" the user has to say so.
- **"Never asks" stays what it is.** It isn't given a sandbox without the user's choice, and its text says when it has none.
- **Folders that may be written too** are a list for each project, such as `~/.npm` and `~/.cargo`. We offer the usual ones and add none by ourselves. A shared cache is also a way out: something put there runs in another project later. A cache of our own for each project would be safer, and costs disk space and time.
- Our own **file tools** don't change. They are already kept in the project by the server.
- **Terminals** are the user's own and stay outside.

## If we build it

1. **The command tool on macOS,** "in the project", off at first, with `sandbox-exec` around the shell. It becomes the command in the same process, so stopping, limits and finding left-over processes should work as today. That has to be tested.
2. **The network** as a second setting, and the answer "Allow in the sandbox, ask outside".
3. **Folders of a project,** with the usual caches offered.
4. **Linux** with `bwrap`, after a trial like this one. In containers it often isn't allowed.
5. Then decide whether it is on by default for new projects.

**What has to be tested before 1:** every attack from the tables above with the real server, a project whose path has quotes or brackets (the path must go in with `-D`, never into the profile's text), a project that holds our folder or the home folder, several folders, a worktree whose `.git` lies elsewhere, and a hard link that was there before.

## Questions

1. **Should it be on for new projects?** We'd say no at first, and yes once it has been used for a while. Something that breaks builds gets switched off for good.
2. **Should reading be limited too?** We'd close our own folder always, and offer `~/.ssh`, `~/.aws` and the like as a choice. Closing all of the home folder breaks most tools.
3. **Is `.git/config` closed?** We'd say yes, with "Run outside" for `git remote add`.
