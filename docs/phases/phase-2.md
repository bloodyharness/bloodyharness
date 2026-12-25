# Phase 2: remote servers

Status: built on 2026-12-25, except for the [parts left out](#left-out-for-now). Connecting, installing, updating and the screens were tested with temporary SSH servers on one Mac. [Much is still untested](#not-tested-yet), above all a real network and Linux.

## Goal

Use the same app with servers on other machines: on your network, in the cloud, or behind several others. Work goes on there while your laptop sleeps.

## Scope

**In**

- Add, name, edit and remove servers. Switch between them.
- Reach them through SSH, with any number of jumps, or through a command you write yourself.
- Install the server program on the remote machine and update it, from the app.
- Clear status, and reconnecting after sleep or a network change.
- Remote machines with Linux on x86-64 and 64-bit ARM, and Macs.

**Out**

- Asking for SSH passwords, passphrases or codes inside the app.
- Any network port of our own.
- Windows machines, 32-bit devices and starting at login.
- Copying threads or keys between servers, and one list with the threads of all servers.

## Done when

- Starting from a machine that has only SSH, a user adds it, installs the server from the app and gets a streamed reply, without using a terminal there.
- The same works for machine 3 through machines 1 and 2, with our program only on machine 3.
- Pulling the network cable during a reply shows "reconnecting" within a minute. Plugging it back in shows the full reply, with nothing lost or repeated.
- Closing the laptop lid for ten minutes during a reply gives the same result.
- An app with a newer version offers to update the server, and lets running replies finish first.
- Every failure in the [table below](#when-it-does-not-connect) shows its own message.
- The local server and two remote ones work at the same time, without mixing up threads.

## Design

### A saved server

```blood
// In `client`
pub struct SavedServer { pub id: str, pub name: str, pub reach: Reach }
pub enum Reach {
    Here,
    /// `host` and each jump are what you would type after `ssh`: a name from your SSH config, or `user@host`.
    Ssh { host: str, jumps: Vec<str> },
    /// Any program whose input and output lead to a server, such as a container tool.
    Command { program: str, args: Vec<str> },
}
```

Saved in `.bloodyharness/app/servers.json` on the machine with the app. The local server never reads or writes that folder, which keeps one writer per file. `client` owns the code, with the same care for broken files as `store`.

If your SSH config already has the jumps (`ProxyJump`), leave them empty. Logging in from machine to machine, where each holds the key for the next, is possible with `Command`. The machines in the middle can then read the traffic, so the form doesn't offer it.

### The connection

`client` can already [run a program](../architecture/client-server.md#the-connection) and use its input and output. Phase 2 builds the command:

```
ssh -T -a -x -e none
    -o BatchMode=yes -o ConnectTimeout=15
    -o ServerAliveInterval=15 -o ServerAliveCountMax=2
    -J machine-1,machine-2 -- machine-3 '<start script>'
```

| Part | Why |
|---|---|
| `BatchMode=yes` | Never waits for an answer nobody can give |
| `ServerAlive...` | Notices a dead connection after about 45 seconds. This replaces the advice to set it yourself |
| `-a -x` | Doesn't lend your SSH agent or screen to the other machine |
| `--`, and refusing names that start with `-` or contain spaces or commas | A name can't become an option |
| Nothing about host keys | Your own settings decide |

`ssh` must start in a new session, without a terminal, and with `SSH_ASKPASS_REQUIRE=never`. These options don't apply to jumps, so a jump could otherwise ask a question in the terminal that the app was started from.

The start script runs through `/bin/sh -c`, because the login shell may be another one. It starts `~/.bloodyharness/bin/bloodyharness-server connect`, or prints a marker with the system and processor type if the program isn't there. The full path matters, since SSH commands often get a short `PATH`.

Some machines print a greeting first. The client ignores up to 64 KB of lines before our start script runs, even if they look like our messages.

This path was [tested over real SSH](../reference/experiments.md#the-bridge-over-real-ssh) with up to two jumps, but only on one Mac.

### Several servers at once

The app connects to the local server and the last one you used. A server you open stays connected until you disconnect it or quit, so its unread marks keep working.

Each server gets its own `client.Link` and its own `app.State`. IDs and event numbers are only unique per server, so nothing is shared between them. `protocol.Harness` stays as it is: the layer `protocol.At(id)` leads to one server. `app.servers.State` holds the list, one set of screens for each server, and which one is shown.

What that means when you switch:

- **Drafts** belong to their server. Leaving a server saves what you typed there, and closing the window saves the drafts of all.
- **Forms** with unsaved text, such as instructions, are still there when you come back.
- **An export** goes on. The question where to save it comes even if you look at another server, and "Saved as" stands where you asked for it.
- **Notifications** come from every connected server, and a click leads to the right one. The number on the icon counts the questions of all.
- **The thread that was open last** is remembered with its server, and opens again if that server is the one shown at the start.
- **Files of another machine** can't be opened in Finder or in your editor.
- **What a server can do** is asked of each one, so an older server offers less.
- **How the app looks, and the notification settings,** belong to this computer and are the same for all servers.

**A new address may be another machine.** So the app then starts afresh for that server, and sends nothing there that was meant for the old one. If something you typed isn't saved yet, the form says so before it changes the address.

### Installing and updating

```
┌──────────────────────────────────────────┐
│ build-box doesn't have the server yet.   │
│ Linux, x86-64 · 2.9 MB                   │
│ Goes to ~/.bloodyharness/bin             │
│                    [Cancel]  [Install]   │
└──────────────────────────────────────────┘
```

1. The app has the server program for each system in its own folder. It downloads nothing.
2. After you agree, it sends the file through SSH to a temporary name, checks its SHA-256 where the machine has a tool for that, and starts it with `--version`.
3. Only then does it rename it into place. A failure leaves the old one untouched.

The Linux programs are static, so they don't depend on the system's libraries.

| Versions | What the app does |
|---|---|
| Same protocol version | Connects. Offering a newer build quietly is [left out for now](#left-out-for-now) |
| Server is older | "Update build-box?" Installs, sends `Shutdown { when: WhenQuiet }`, waits, reconnects. **Update now** stops replies, keeping their text |
| Server is newer | "Update this app." Never installs an older server, or two computers would keep replacing each other's |
| Installed through `Command` | Shows the versions. You update it yourself |

This needs changes to `Hello` and `Shutdown`, listed under [change now](phase-3.md#change-now).

### When the network drops

- Replies carry on and are saved on the server, as they do today when the app closes.
- The app keeps showing what it has, marked "Reconnecting". You can read and type, but not send.
- It tries again after 0.25 seconds and then less often, up to every 30 seconds for SSH, and at once when the computer wakes or you click **Try now**. A connection that keeps breaking within 10 seconds counts as failed, so it is tried less often too.
- Problems that need you aren't tried again by themselves: a refused login, an unknown or changed key, no program, or a wrong version. SSH servers can lock out a computer after repeated failed logins.
- After reconnecting, it fetches the thread list and the open thread again, as now.
- A message that may or may not have arrived is compared with the fetched thread. If it isn't there, it goes back into the message box. Nothing is sent twice.

An idle server still exits after 10 minutes. The next connection starts it again.

### When it does not connect

| Cause | What you see |
|---|---|
| Unknown host key | "Your computer doesn't know this machine yet. Run `ssh build-box` in a terminal, check the fingerprint, then try again." With **Copy command** |
| Changed host key | "This machine's identity has changed. That can be a reinstall or an attack." No way around it in the app |
| Login needs a password, passphrase or code | How to use an SSH key and agent. An open `ControlMaster` connection from a terminal should also work, if your SSH config has one |
| Name not found, refused or timed out | Which machine, and the last lines from `ssh` |
| No server program | The install question |
| No program for this system | Which system it is, and which ones we support |
| Program can't run | For example, a home folder that forbids programs |

The app recognises these by exit status and by the text from `ssh`, which it always shows as well. It runs `ssh` with `LC_ALL=C` so that the text doesn't depend on your language.

### Accounts and keys

Each server has its own accounts, models and keys, in its own files. Settings always names the server they belong to.

- **Add my accounts from...**, which is [left out for now](#left-out-for-now), copies the settings of an account from another server but not its key, because keys never come back out. You enter the key again.
- A key you enter goes through SSH to that machine's `secrets.json`. The app says that administrators of that machine can read it.
- Environment variables and sign-in commands are those of the remote machine, and `localhost` means that machine too.

### What the user sees

```
┌────────────────┐
│ build-box    ▾ │   ● This Mac
│ ● Connected    │   ● build-box
├────────────────┤   ○ pi          reconnecting
│ + New thread   │   ─────────────
│ Thread A  ●    │   + Add server…
```

With only this computer there is no menu, just **Add a server…** at the bottom of the sidebar. With more servers, the name of the shown one stands above **New thread**, or in the top strip while the sidebar is hidden. ⌘K has an entry for the servers too.

The menu marks servers with unread threads. **Add a server…** asks for a name, a host and optional jumps, with **Test** showing each step: reached, logged in, program found, versions match. Hosts from your SSH config aren't listed yet.

## Security

- The remote machine is trusted with what you do there: threads, keys and later projects. It is not trusted with your computer. Everything it sends is treated as data, with the existing size limits.
- `Command` runs on your computer, so it can only come from your own settings. Nothing a server, project or model sends can add or change a saved server.
- Text from `ssh` and from remote machines is shown as plain text, without control characters.
- No agent forwarding, no open ports, and no changes to your SSH files.
- The remote socket and files stay readable only by you, as they are locally.

## Left out for now

- **Add my accounts from...**
- The quiet offer of a newer build when the protocol version is the same. An update is offered only when the server is too old to talk to.
- Hosts from your SSH config as suggestions.

## Not tested yet

- The programs for Linux and Intel Macs. They are built, but were never started.
- A real network, a cloud machine and a machine on your own network. Every test ran on one Mac, with up to two jumps.
- A laptop that sleeps during a reply. Tests only froze the connection and killed `ssh`.
- A full disk on the other machine, and a home folder that forbids programs. Only the messages for them were tested.
- A click on a real macOS notification with several servers.

## Milestones

**0. Shared parts first.** Lead only.

- [x] `SavedServer`, `Reach`, the service `Servers` (in `protocol`), and the list of connection problems as an enum, so the app and `client` agree.
- [x] The user has a Linux machine and tests on it by hand. `scripts/test-on-linux.sh` is the one script that runs the server tests and reports the result.
- [x] `scripts/build-servers.sh` builds the server for both kinds of Mac and of Linux on a Mac, in about 6 minutes. The Linux ones are static. Only the one for Apple Silicon has been run so far. Shipping the others needs the licence texts of musl (MIT) and compiler-rt (Apache 2 with LLVM exception).

**1. Build the parts**, at the same time:

| Builder | Owns | Works against |
|---|---|---|
| Connect | `packages/client`: SSH command, skipping greetings, problems, reconnecting | A fake `ssh` program, then a temporary SSH server on the same machine |
| Install | `packages/client/install`: finding the system, sending, checking, updating | The same |
| App | `packages/app/servers` and the menu | Several in-memory servers |
| Builds | Build scripts for all four server programs | The user's Linux machine, tested by hand |

**2. Connect and test**

- [x] The app's screens, without a window, with temporary SSH servers and a jump: add, test, install, reply, cut off, go on. Three servers at once were tested below the screens.
- [x] A frozen network, a killed `ssh` and a wrong version in both directions.
- [ ] Sleep and a full disk.
- [ ] A real cloud machine and a real machine on the network. A small ARM device too, if there is one.

## Risks

| Risk | Plan |
|---|---|
| Some Linux systems end all of a user's programs at logout, including our server | Test on common systems. If it happens, explain `loginctl enable-linger`. Starting at login solves it properly |
| The programs for Linux and Intel Macs have never been started | The user's test on Linux. An Intel Mac, or Rosetta, for the other |
| Waiting for a program wakes the app 50 times a second for each remote server | Measure the power use. Blood offers no way to wait for both a program and the app |
| A lost connection leaves a client counted on the server for a long time, so it doesn't go idle | Harmless on most machines. Measure on small ones |
| Our SSH options clash with someone's config | `Command` always works as a way out |

## Questions for you

1. **Is it fine that you must trust a new machine once in a terminal,** rather than in the app? Recommended: yes. It keeps that decision with `ssh`.
2. **Which small devices matter to you?** Recommended: 64-bit only.
