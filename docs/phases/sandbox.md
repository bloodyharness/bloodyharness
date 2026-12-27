# A sandbox for commands

Status: steps 1 and 2 are built for macOS, 2026-12-27, and off until the user turns it on. The page begins with [what is built](#what-is-built). The rest is the trial before it, on macOS 26 (Darwin 25.5) with `sandbox-exec`, in temporary folders with a home of their own. What wasn't tried says so.

## In short

- **It works on macOS and costs about 9 ms for each command.** Writing only in the project, not reading our own folder and not reaching our server's socket all held.
- **Git, C, Rust, Python and npm work** with a few folders more. **Programs that lock themselves in don't:** Swift's package manager, and Codex's own sandbox.
- **It doesn't keep secrets by itself.** With the network open, a command can still read your files and send them away. So a mode without questions is only much safer with the network closed too.
- **So it is built** for our own command tool, as a setting that is off at first, with the network as a second choice. Harnesses keep their own sandboxes.

## What is built

In Settings > Permissions, and in the permissions of a project or a thread:

| Setting | Choices | At first |
|---|---|---|
| Commands can write | Anywhere, in the project | Anywhere, so there is no sandbox |
| Commands can reach | The network, this computer only, nothing | The network |
| Keep my logins unreadable | Yes, no | Yes |
| Commands in the sandbox ask | As the mode says, only to leave it | As the mode says |

The last three count only in the sandbox. Each comes from the closest level that says something about it: thread, project, Settings.

**What is always closed in it:**

- Our own folders, for reading, writing and their sockets, also when the project holds them.
- **All of the project's `.git`, apart from what everyday work writes there:** `HEAD` and names like `MERGE_MSG`, the index, `objects`, `refs`, `logs`, `info`, the state of a merge, rebase or cherry-pick, and `lfs`. So `config`, `hooks`, `commondir`, `modules` and `worktrees` can't be changed, replaced or renamed, nor `.git` itself. Commits, branches, tags, stashes, merges, rebases, fetching and `git gc` work. `git remote add`, submodules and `git worktree add` have to run outside. So does `git init` in the project's own folder: it fails there with "Operation not permitted" and leaves everything as it was, with a `.git` there or without. In a subfolder it works, see [what the sandbox doesn't stop](#what-it-doesnt-stop).
- Right in the project's folder: **what harnesses and editors start programs from**, such as `.claude`, `.mcp.json`, `.codex`, `.opencode`, `opencode.json` and `.vscode`. See [the table](#files-that-others-run). They can be read. `git switch` to a branch where they differ goes through, and leaves them as they were.
- **The files of the project that an MCP server of yours starts from,** if it [starts in the project](mcp.md#where-a-program-starts): the ones that its command and its variables name. They can be read. So a build that writes such a file fails in the sandbox.
- Sockets, apart from those in the project and in the command's own temporary folder, the SSH agent's and the one that looks up names. So Docker and tmux can't be reached.
- What we keep in the temporary folders that all your programs share, for reading, writing and sockets, whenever it was made. All of these names begin with `bh-` or `bloodyharness-`.
- Signals to programs outside. Opening apps and controlling them with Apple events are closed as well, but whether nothing gets around that wasn't tried.

**Each command has a temporary folder of its own.** `TMPDIR` leads there, and Apple's libraries and Clang's module cache are led to a second one. Both are removed when the command and all it started have ended. If something is left running, they stay until that has ended, also over a restart of the server. **The folders that all your programs share can be read, and not written:** not the one for temporary files, nor the one for caches, nor `/tmp`.

**Logins** are `~/.ssh`, `~/.aws`, `~/.gnupg`, and what you added to the secret names that is a path, such as `work/keys`. `known_hosts`, `config`, `config.d` and `*.pub` in `~/.ssh` stay readable.

**Leaving it.** The question of a command has the button "Run outside of the sandbox", which counts once. The model can ask for it too, with a reason that the question shows. No list of allowed commands covers it.

**In "Never asks"** nothing gets out. There the file tools keep to the same limits: the project only, nothing in our folders or the logins, and no change in a `.git`. Otherwise the model could write with them what a command can't. For `.git` they are stricter than commands: everything in one is closed to them, at any depth in the project, and whether it is there yet or not. So they can't make a repository out of a folder either.

**Never silently without it.** If `sandbox-exec` is missing or refuses, the command doesn't run and says why. A server on Linux refuses the setting, and the app says that Linux has none yet. An older app that saves permissions leaves it as it is.

**What the model is told:** that commands run in a sandbox and what they reach, and after a refusal what isn't allowed, and that `sudo`, `chown` and `chmod` won't help.

**Where:** the rules in `packages/tools/sandbox.blood`, the setting in `packages/protocol/permissions.blood`, the server's part in `packages/server/calls.blood`, the page in `packages/app/settings/rules.blood`.

### What building it showed

- **`~/.ssh` can't be closed completely.** `git fetch` over SSH then failed even with a key in the agent: `ssh` couldn't read `known_hosts` and refused the server. With the four exceptions above it worked, and the private key stayed closed. A key that isn't in an agent needs "Run outside".
- **A folder around ours could be renamed.** With the home folder's parent as the project, `mv home h2` made our keys readable, since the rules go by paths. Now no folder around a closed one can be renamed.
- **The shared temporary folder was a way out.** At first it was open, since compilers wrote there. But a harness's desk lies in it, with a `settings.json` that names the program Claude Code runs for each question. A command could change that, and connect to the socket beside it. The first tests missed it, because their `TMPDIR` was a folder in the test. The new ones use the real one.
- **Nothing needs the shared folders for writing** that we tried: Git, `cc`, `swiftc`, Python with `venv` and processes of its own, `pip`, `codesign`, Node and npm without the network. It costs this:
  - Clang's module cache begins empty for each command. `cc -fmodules` took 1.3 s, and the first `swiftc` 2.5 s instead of 1.0.
  - `xcrun` says that it can't write its cache `xcrun_db` when something isn't in it, and works. That file stays closed because it says which program `git` or `cc` is, also outside of the sandbox.
  - `/usr/bin/mktemp` only knows the shared folder. So a small `mktemp` of ours comes first in `PATH`. A script that calls it by its whole path, or a template in `/tmp`, fails.
- **`.git/commondir`** makes Git read another folder's configuration. It wasn't on the first list.
- **A list of what is closed in `.git` was the wrong way round.** The rules see only the name that something is moved to, not what is in it. So a folder with its own `config`, moved to `.git/modules/m`, replaced a submodule's configuration, and one in `.git/worktrees` made our program run at the next `git status` in that worktree. Now the list says what is open.
- **Removing a command's temporary folder must never go by paths.** A program can leave the session with two forks, and then we take the command for ended while it still runs. By swapping folders with links, it made us change the rights of a folder outside. Now only what was opened, without following a link, is changed. Afterwards, in 30 rounds, the rights and the number of files of the folder outside stayed the same. **Not measured:** whether the swaps were under way during our removal, and whether the old removal does harm in the same rounds.
- **A `TMPDIR` in the project** could be renamed, and then our folders in it were open. Now it can't be.
- **`sed -i` as Git's editor failed, one that writes beside and renames didn't.** With `GIT_EDITOR` set to a script that writes `COMMIT_EDITMSG.new` and renames it, `git commit --amend` changed the message in the sandbox. `sed -i` on `.git/COMMIT_EDITMSG` says "Operation not permitted" there, and works on a file of the project, and on both without the sandbox. The names that may be written in `.git` are a list, and `COMMIT_EDITMSG.new` is on it. That the name of `sed`'s own copy isn't on it is our reading of the rule.

### What it doesn't stop

- **Reading your other files,** and sending them away if the network is open.
- **The environment of your other programs.** Any program of yours can read it on macOS, and no rule that we tried stopped that. So the key of an account that comes from an environment variable can be read from our server's process, in the sandbox and outside. We never pass it on to a command ourselves.
- **A repository in a subfolder,** or one without `.git` in the project itself, can have a configuration that runs programs. **A `git status` in the project is enough for that:** a command can enter the subfolder into Git's index, and Git then asks it with that configuration (`core.fsmonitor`, tried). Your terminal, an editor or a harness may do that by itself. Our own view of changes runs no Git and no programs. Closing it for commands would mean that `git clone` and `git init` can't be used anywhere in the project. The file tools in "Never asks" can't make or change one.
- **What you run later:** a build script, a test, `package.json`, `.envrc`, a hook that Git finds in the project, such as Husky's.
- **The shared folders for temporary files** can be read: what your other programs have there, apart from ours.
- **The keychain.** No rule of ours closes the way to it. Whether `security` gives a command a password without macOS asking you wasn't tried.
- **A rebase that a command left unfinished.** Its list of steps lies in `.git/rebase-merge` and can name commands, which your `git rebase --continue` runs. Closing it would mean no rebase in the sandbox.
- **A program that leaves the command's session** isn't found any more, so Stop doesn't reach it. It stays in the sandbox. Its temporary folder can stay behind too, until macOS removes it.
- **Shared memory of your other programs.** A command that knows its name can read and change it (tried).
- **Instructions for a model,** such as `AGENTS.md` and `CLAUDE.md`, can be changed, and a harness follows them later with its own rights. Models change them often, so they are open.
- **A hard link that was there before** leads out.
- **A proxy on this computer** leads to the network when only this computer can be reached.

### Files that others run

What a program reads from the project and then starts something from. "Closed" means for writing, by commands, and by the file tools in "Never asks". In the other modes the file tools ask, also in "Allow edits". One list counts for all of it. Names are compared as a disk compares them: capitals, and letters such as `ſ` that it takes for an `s`, make no other name.

| What | Who starts it | Without a further question? | In the sandbox |
|---|---|---|---|
| `.claude` with `settings.json`, hooks, skills and agents, and `.mcp.json` | Claude Code | We ask before the first use, and again after a change, also in "Never asks" | Closed |
| `.codex` with `config.toml` | Codex | By itself yes (tried with the real one). [We ask first](harnesses.md#what-a-project-can-make-them-run), also in "Never asks" | Closed |
| `opencode.json`, `opencode.jsonc`, `.opencode` with plugins | OpenCode | By itself yes (tried with the real one): MCP servers and plugins. We ask first, also in "Never asks" | Closed |
| `.gemini`, `.qwen`, `.cursor`, `.factory`, `.vibe`, `.goose`, `.crush`, `crush.json`, `.crushrc`, `crushrc`, `.grok`, `.kimi`, `.kimi-code`, `.copilot`, `.cline`, `.clinerules`, `.lsp.json`, `.agents`, `.agent`, `_agents`, `_agent`, and in `.github`: `mcp.json`, `hooks`, `copilot`, `extensions` | The other harnesses | We ask first, for the names in their documentation. None was tried | Closed by name |
| `.vscode`, `.idea`, `.zed` | Editors | Not tried | Closed by name |
| `.git/config`, `.git/hooks`, `.git/commondir`, and the same in `.git/modules` and `.git/worktrees` | Git | Yes | Closed in the project's own folder, also when it has no `.git` yet. In a subfolder: closed for the file tools in "Never asks", **open for commands** |
| The desk of a harness in the shared temporary folder: `settings.json`, `instructions.md`, `lock` and the socket `s` | Claude Code runs the program that `settings.json` names for each question | Yes, by its documentation. What it does with a file that changes while it runs wasn't tried with the real one | Closed |
| Our own files | Our server | Nothing of ours is kept in a project. Our folder holds the settings and the programs for updates | Closed |

**That Codex and OpenCode run what a project names isn't about the sandbox alone:** a project that you have just downloaded would do the same with its first thread. So [we ask first](harnesses.md#what-a-project-can-make-them-run).

**`.github` itself can't be made, renamed or removed by a command,** since a folder that was made elsewhere could already hold hooks. What else is in it, such as `workflows`, can be changed. Where there is no `.github` yet, the file tools can make one, and a command has to run outside.

Limits: only right in the project's folder. A harness that you start in a subfolder reads what is there, and so do the worktrees in `.claude/worktrees`, which stay open. If one of these names is a link, what it leads to is open. Downloaded packages have such folders too, so closing them everywhere would break `npm install`.

### What was tried to get out

| | Result |
|---|---|
| A linked worktree | Its `.git` and the main checkout can't be written, so a commit there fails. `.git/worktrees` in the main checkout can't be changed |
| Another `HOME` | Changes nothing, since the rules have fixed paths |
| `crontab`, `at` | Can't be started: they change the user |
| `screen`, `tmux` that run outside | Can't be reached. Only `screen` was tried |
| Shared memory | **Goes through,** see above |
| `launchctl`, `open`, Apple events, login items | **Not tried again,** since that would touch your own session. The rules `lsopen` and `appleevent-send` close the last ones by what they are meant for |

`packages/tools/sandbox_tests.blood` and `second_look_tests.blood` have the attacks, and `packages/e2e/sandbox_tests.blood` one where a command in a thread goes for the questions of a harness in another.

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
| Send a signal to a program outside | Refused with a rule for it, which is built |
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
| `ps` | Can't be started, since it belongs to root and changes the user. The last rule of the profile lets it out. It can show the environment of your other programs, but [so can any program in the sandbox](#what-it-doesnt-stop) |
| Installing with Homebrew or `npm install -g` | Must write outside. Not tried, and should need a yes |
| Docker | Not tried. Its socket leads out of any sandbox, so it is closed |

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
| Custom | "Allow in the sandbox, ask outside" became a setting of its own, which counts in every mode. This is the most useful one: tests and builds go on by themselves, and a question comes only for the rest |

- "Run outside" is a question for the user. The model can ask for it with a reason, and the question shows the whole command as today.
- A list of commands that are always allowed means "in the sandbox" there. For "outside" the user has to say so.
- **"Never asks" stays what it is.** It isn't given a sandbox without the user's choice, and its text says when it has none.
- **Folders that may be written too** are a list for each project, such as `~/.npm` and `~/.cargo`. We offer the usual ones and add none by ourselves. A shared cache is also a way out: something put there runs in another project later. A cache of our own for each project would be safer, and costs disk space and time.
- Our own **file tools** are kept in the project by the server, except in "Never asks". This page first said that they are in every mode, which was wrong. With the sandbox on, they now are.
- **Terminals** are the user's own and stay outside.
- **Programs of [MCP servers](mcp.md#with-the-sandbox)** run in the sandbox of their project too. Each server can have folders of its own there, or be let out. Then each of its calls asks.

## What comes next

1. **Folders of a project** that may be written too, such as `~/.npm` and `~/.cargo`, with the usual ones offered. Until then, `npm install` needs "Run outside" or `npm_config_cache=$TMPDIR/npm`. A worktree whose `.git` lies elsewhere needs this too: commits there have to run outside. We don't open that folder by ourselves, because a command could change the file that names it.
2. **Linux** with `bwrap`, after a trial like this one. In containers it often isn't allowed.
3. Then decide whether it is on for new projects.

## Decided

On 2026-12-27, as defaults that the user can change:

1. It is **off for new projects** at first.
2. **Our own folders are always closed** when it is on. Logins are a choice, on when the sandbox is on.
3. **`.git/config`, `.git/hooks` and all else that everyday work doesn't write are closed,** with "Run outside" for what needs them.
