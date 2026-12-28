# Start at login

Status: decided on 2026-12-27. **Most of this is not built, and this page says why.** Two parts are:

- **The data folder that isn't there.** A server never makes a chosen one at a start, says which is missing, and goes on when it is back. See [storage](../architecture/storage.md#when-the-data-folder-isnt-there).
- **Keep running after logout,** a line of a machine in Settings > Machines. It shows `loginctl enable-linger NAME`, runs it only on a click, and has the way back with `loginctl disable-linger NAME`. If the machine refuses, it shows the same with `sudo`.

That line is shown only where `systemd` really ends a user's programs at logout (`KillUserProcesses=yes`), because elsewhere our server stays anyway and lingering would change nothing. It counts from the server's next start: the one that runs still belongs to the login. The next is started by `connect` through `systemd-run --user --scope`. This was tried only with a pretended `loginctl`.

There is no file for `launchd` or `systemd`, and no word `login`. What follows is the plan as it was. It was tried on one Mac without loading anything, and everything about Linux is from its documentation.

## What it is worth

Less than it sounds, because **a server is already started by whoever connects**: the app, and `connect` over SSH. After a restart of a machine, the first click on it brings its server back, with all threads, and with the questions that waited.

| | Today | With start at login |
|---|---|---|
| After a restart | Starts when you connect | Is there already |
| First connection after a restart | Waits until the server is up and has asked your shell for its `PATH`: 5 seconds at most for the shell | No waiting for either |
| Replies cut off by the restart | Stopped, you retry | The same. Nothing goes on by itself |
| Logging out of Linux | The server ends on systems that end a user's programs, unless "lingering" is on | Lingering is on, so it stays |
| Nobody connected for 10 minutes | The server ends | It stays, at 4 to 20 MB of memory |

So on Linux the useful half is **staying after logout**, and that needs no file, only lingering. The rest pays off once a server has something to do without us, such as jobs at fixed times. We have none.

**Recommendation:** build Linux and this Mac as below, small, and say in the app what it does and what it doesn't. If that is too little for the effort, build only the button for lingering.

## In the app

**Settings > Machines**, one line for each machine, off at first:

```
Start at login     Off     [Switch on…]
```

The button only opens a question. It shows, before anything is written:

- what happens: "The server starts when you log in, and stays until you stop it."
- the full path of the file, and its exact content
- on Linux, the command for lingering, if it isn't on yet
- the accounts that won't work, by name (below)
- **Switch on** and **Cancel**

Afterwards the line shows "On", with **Show file** and **Switch off**. What it shows comes from the file each time, not from a setting of ours, so a file that you delete yourself is simply "Off". A file that isn't as we would write it shows "Changed by hand", and we neither overwrite nor delete it without asking.

The server of that machine writes the file, for its own user only, never as administrator. An older server that can't do it says "Update the server first".

## macOS

`~/Library/LaunchAgents/io.github.bloodyharness.server.plist`:

```xml
<dict>
    <key>Label</key>
    <string>io.github.bloodyharness.server</string>
    <key>ProgramArguments</key>
    <array>
        <string>/Applications/BloodyHarness.app/Contents/MacOS/bloodyharness-server</string>
        <string>login</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>ProcessType</key>
    <string>Interactive</string>
</dict>
```

- **We only write the file.** `launchd` reads it at the next login, so nothing is loaded and no server is started by the click. One is running at that moment anyway.
- **No `KeepAlive`.** It would bring the server back after "Stop server now", and again and again while another one has the data: that one ends with status 3. After a crash the app starts it, as today.
- **`Interactive`,** because without it macOS slows the job's processor and disk use a little.
- **macOS has its own switch** in System Settings > General > Login Items. If it is off there, ours can't change that, and `launchctl print-disabled` tells. It may also show a notification when the file appears. What it calls us there wasn't tried.
- **A Mac that you only reach through SSH:** such a file counts when someone logs in at the screen, not through SSH. After a restart with nobody at the screen, nothing starts, and connecting starts the server as today. The question says so. The other way is a file for the whole system, which needs an administrator. We don't offer it.

## Linux with systemd

`~/.config/systemd/user/bloodyharness-server.service`, and the link in `default.target.wants` that `systemctl --user enable` makes:

```ini
[Unit]
Description=BloodyHarness server

[Service]
ExecStart="/home/me/.bloodyharness/bin/bloodyharness-server" login
SuccessExitStatus=3
Restart=no
TimeoutStopSec=10

[Install]
WantedBy=default.target
```

- **Lingering is part of it.** Without it, systemd ends a user's services about 10 seconds after the last logout, also where our server survives today. So a service without lingering would be **worse than now**. We switch on both or neither.
- **The right to it.** `loginctl enable-linger` for yourself is allowed without a password by systemd's own rules (read for versions 249 and 252, and the newest). A machine's administrator can forbid it, and some have no polkit to ask. Then we write nothing, and show the command for an administrator: `sudo loginctl enable-linger me`.
- **Lingering is for all of your services,** not only ours. The question says so.
- **We don't start the service** at the click, for the same reason as on a Mac.

## Without systemd, and in a container

Nothing. The line says: "Nothing here starts programs at login. The server starts when you connect." We look for `/run/systemd/system`, as `connect` does today, and whether `systemctl --user` answers. We don't write to `cron` or to your shell's files.

## The word `login`

A new word for the server, because `serve` alone would miss two things:

1. **`PATH`.** `connect` asks your login shell for it, and `login` does the same before it serves, in the same process. Else commands and harnesses could be other programs than today, or not be found.
2. **A data folder that isn't there.** `login` never makes one. It ends with a message if our folder or the chosen data folder is missing.

The second is not only about login. **Tried today with `serve`:** if the data folder is set to a disk that isn't mounted, and you may write to the place where it would be, the server makes a new, empty folder there and runs. All threads seem gone. On a Mac it fails instead with "Permission denied", because `/Volumes` is protected. At login a disk is more often late, but it can happen already now when you connect. It should be repaired by itself, for a data folder that you chose: make it when you choose it, never when starting.

## Variables of your shell

A server started at login has only what the system gives: no keys from `.zshrc` or `.bashrc`.

- **Affected are accounts that sign in with "Environment variable".** The question names each: "Work and Lab read their key from OPENAI_API_KEY and LAB_KEY, which won't be there."
- **How we know:** the server compares with `launchctl getenv NAME` on a Mac and `systemctl --user show-environment` on Linux. A variable that is there stays unmentioned. We never show or write its value.
- **Harnesses and commands** get the same few variables. Those with a login of their own work. For the others we can only say it in general, because we don't know what each reads. An entry's own variables are kept with us and still work.
- **What you can do:** save the key in the account, or use "Command". We never put a key into these files.
- **It isn't quite new:** the app started from Finder, and SSH, don't read `.zshrc` for this either.

## Stop when idle

While it is on, the server doesn't stop when idle. Otherwise it would start at login and end 10 minutes later. Your setting stays as it is, isn't used meanwhile, and the line "When idle" says why. Switched off, it counts again.

"Stop server now" still stops it, until the next login or until you use that machine.

## Updates, moving, switching off

| What happens | What we do |
|---|---|
| Our server is updated on another machine | Nothing. The path stays `~/.bloodyharness/bin/bloodyharness-server`. The new one is started by `connect`, and with lingering on it outlasts a logout as today |
| The app is updated in its place | Nothing |
| The app is moved | The file points to nothing, and nothing starts at login. When the app starts, it sees that and offers to write the new path. It doesn't do it by itself |
| The app runs from a disk image or from a place that macOS made up for it | Can't be switched on: "Move the app to Applications first" |
| The data folder is moved | Nothing. The setting is read at each start, and the file names no folder |
| `BLOODYHARNESS_HOME` or `BLOODYHARNESS_DATA_DIR` is set, or a development build | Not offered, because the file wouldn't lead to the same data |
| Switched off | The file and the link go. The running server stays, and stops when idle again |
| Lingering | If we switched it on, a comment in the unit says so, and switching off asks whether to take it back. If it was on before, we leave it |
| A machine is removed from the list | It asks whether to switch this off there first |

We don't call `launchctl bootout` or `systemctl stop`, because that would end a running server in the middle of its work.

## Safety

- Only the app's user can switch it on. A model's commands can't talk to the server, and writing into `LaunchAgents` and `systemd/user` already counts as a hidden change, which has a permission rule of its own.
- The path is written so that no character in it can become anything else: XML on a Mac, and quotes, `\`, `%` and `$` in the unit. A path with a line break is refused.
- The files belong to the user, with the rights `0644`, and are replaced in one step.

## Tried, with nothing loaded

A server was started as `launchd` would do it: from `/`, with a bare environment, in a temporary home.

| | Result |
|---|---|
| It runs, up to its socket | Yes, after 321 and 748 ms. The program had just been copied, so this is not the time of a usual start |
| Memory just after starting | 4.4 MB |
| A second server on the same data | Ends with status 3 |
| SIGTERM, nothing to do | Status 0 after 1 ms |
| Data folder on a missing disk, may not write there | Status 1, and says why |
| The same, may write there | **Runs with a new, empty folder** |
| The file with `&`, `<`, `>`, quotes, `'`, `ü`, `$` and `%` in the path | `plutil` finds it valid and reads the same path back |

**Not tried:** a real login, logging out of a Mac while a server runs, what macOS shows about us, and all of Linux.

## Steps

1. The data folder that isn't there, by itself, because it counts today. **Done.**
2. The word `login`, the two files, and reading them back. Tests with a temporary home and pretended `launchctl`, `systemctl` and `loginctl`.
3. The line and the question in Machines, with one test from the app's own click through a real server.
4. `docs/testing-by-hand.md`: login, logout and restart on a Mac and on Linux.

## Sources

`man launchd.plist`, `man launchctl` on macOS, [loginctl](https://www.freedesktop.org/software/systemd/man/latest/loginctl.html), [logind.conf](https://www.freedesktop.org/software/systemd/man/latest/logind.conf.html), [systemd's rules for lingering](https://github.com/systemd/systemd/blob/main/src/login/org.freedesktop.login1.policy), [Apple on background items](https://support.apple.com/guide/deployment/manage-login-items-background-tasks-mac-depdca572563/web), [an Apple engineer on agents and sessions](https://developer.apple.com/forums/thread/696859).
