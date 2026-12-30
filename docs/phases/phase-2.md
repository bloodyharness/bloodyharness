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
- Passwords, passphrases and codes that `ssh` asks for. [Built](#when-ssh-needs-an-answer), except for keeping them in the keychain.

**Out**

- Any network port of our own.
- Windows machines, 32-bit devices and starting at login.
- Copying threads or keys between servers, and one list with the threads of all servers. The list is planned in [one list for all machines](one-list.md). Keys stay where they are.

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
    /// `host` and each jump are what you would type after `ssh`: a name from your SSH config, `user@host`,
    /// `user@host:2222`, `ssh://user@host:2222`, or an IPv6 address such as `[::1]:2222`.
    Ssh { host: str, jumps: Vec<str> },
    /// Any program whose input and output lead to a server, such as a cloud tool. For containers, see containers.md.
    Command { program: str, args: Vec<str> },
}
```

Saved in `.bloodyharness/app/servers.json` on the machine with the app. The local server never reads or writes that folder, which keeps one writer per file. `client` owns the code, with the same care for broken files as `store`. An entry of a kind that only a newer app knows isn't shown, but stays in the file.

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
| `BatchMode=yes` | Never waits for an answer nobody can give. Left out when [the app can ask](#when-ssh-needs-an-answer) |
| `ServerAlive...` | Notices a dead connection after about 45 seconds. This replaces the advice to set it yourself |
| `-a -x` | Doesn't lend your SSH agent or screen to the other machine |
| `--`, and refusing names that start with `-` or contain spaces or commas | A name can't become an option |
| Nothing about host keys | Your own settings decide |

`ssh` must start in a new session, without a terminal, and with `SSH_ASKPASS_REQUIRE=never` unless the app can ask. These options don't apply to jumps, so a jump could otherwise ask a question in the terminal that the app was started from.

The start script runs through `/bin/sh -c`, because the login shell may be another one. It starts `~/.bloodyharness/bin/bloodyharness-server connect`, or prints a marker with the system and processor type if the program isn't there. The full path matters, since SSH commands often get a short `PATH`.

For the same reason, `connect` asks your login shell there for the full `PATH` when it starts the server, as the [app does on this computer](../architecture/client-server.md#what-the-client-promises-the-app). Without that, the server wouldn't find `claude`, `node` or anything else that you installed for yourself.

Some machines print a greeting first. The client ignores up to 64 KB of lines before our start script runs, even if they look like our messages.

This path was [tested over real SSH](../reference/experiments.md#the-bridge-over-real-ssh) with up to two jumps, but only on one Mac.

### Several servers at once

The app connects to every saved machine at the start, except those you switched off in **Machines**. At the start it never asks anything by itself: a machine that needs an answer from you gets a row in the list. All threads stand in [one list](one-list.md).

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
| Server is older | Updated [by itself](one-list.md#keeping-our-server-up-to-date) once nothing runs there. With "Ask first", or after a failure: "Update build-box?" Installs, sends `Shutdown { when: WhenQuiet }`, waits, reconnects. **Update now** stops replies, keeping their text |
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
| Unknown host key | The app [asks](#when-ssh-needs-an-answer) whether this is the right machine. If you say no, or nobody was there to ask, it says how to check the fingerprint |
| Changed host key | "This machine's identity has changed. That can be a reinstall or an attack." No way around it in the app |
| Login needs a password, passphrase or code | The app [asks for it](#when-ssh-needs-an-answer) |
| Login refused | That neither key nor password worked, and that cloud machines often want another user name, such as `ubuntu` or `ec2-user` |
| A key file that can't be used | [What is wrong with it](#three-kinds-of-machines) and what to do |
| Name not found, refused or timed out | Which machine, and the last lines from `ssh` |
| No server program | The install question |
| No program for this system | Which system it is, and which ones we support |
| Program can't run | For example, a home folder that forbids programs |

The app recognises these by exit status and by the text from `ssh`, which it always shows as well. It runs `ssh` with `LC_ALL=C` so that the text doesn't depend on your language.

### When ssh needs an answer

**Written on 2026-12-26. The keychain has only been tried with pretend ones.** What `ssh` does was read in the source of OpenSSH 10.2 and in its release notes.

#### Three kinds of machines

| The machine | What you fill in |
|---|---|
| Works by itself, through your SSH config or agent | Nothing more, as before |
| Wants a certain key, such as a `.pem` file | **Key file**, with **Choose…** or a typed path. `~` is allowed |
| Wants a password, as many at home do | Nothing. The app asks when it is needed |

You don't have to know which kind it is. **Test** finds out, asks for what is missing, and says what is wrong.

**The key file.** The app saves only its path. `ssh` gets it with `-i` and `IdentitiesOnly=yes`, so other keys in your agent aren't tried before it. It is for the machine itself. For jumps, `ssh` takes no key on its command line, so those use your SSH config, your agent or a password. The path can't contain `%`, `$` or quotes, because `ssh` gives these a meaning.

Before it starts `ssh`, the app looks at the file's permissions and its first 4 KB:

| Problem | What the app says |
|---|---|
| Not there, or can't be read | So, with the name |
| Others can read it, as with most fresh downloads | `ssh` refuses such a key. **Let only me read it** changes that, and the app tries again |
| From PuTTY (`.ppk`) | How to export it with PuTTYgen |
| The public half (`.pub`) | To choose the private one |
| Something else | That it isn't a private key |

#### How it works

`ssh` can start another program to ask for it (`SSH_ASKPASS`, with `SSH_ASKPASS_REQUIRE=force`). That is our server program on this computer. It passes the question to the app through a socket and prints the answer for `ssh`. Each `ssh` on the way inherits this, so it works with any number of jumps.

- We leave out `BatchMode=yes`. Keys and agents are still tried first.
- **It needs OpenSSH 8.5 or newer on this computer.** From that version on, `ssh` puts `(user@machine)` before each question that comes from another machine. Without that, a jump could ask for another machine's password and get it. With an older `ssh`, everything stays as it is today.
- The time to connect doesn't run while a question is open. The other machine has its own limit, often 2 minutes. When that is over, the app says so, and you try again.

**What you see**

```
┌──────────────────────────────────────────────┐
│ Password for me@build-box                    │
│ [••••••••••••                              ] │
│ Show                  [Cancel]  [Continue]   │
└──────────────────────────────────────────────┘
```

It opens for the server that is shown, after you asked for the connection, or stands in the form while you test. It never opens over something else, or by itself. **Remember on this computer** is off each time, and stands there only if there is a keychain.

| `ssh` asks for | What the app offers |
|---|---|
| A password | The field, and "Remember on this computer" |
| The passphrase of a key | The same, and **Go on without this key**, because `ssh` then tries the next one |
| Anything else, such as a code | The field only. A code works once, so it is never kept |
| Whether to trust a new machine | `ssh`'s own text with the fingerprint, and **Don't connect** or **Trust this machine**. Enter means no |
| Touching a security key | A note without a field. It goes away when `ssh` has what it needs |

A question from another machine is shown as plain text, with at most 1,000 characters, and with the machine's name from `ssh`. What the machines said before, such as "Enter the code from your app", stands above it.

After you trust a machine, `ssh` itself notes that in your `known_hosts` file, as in a terminal. A changed key is still refused.

**When it asks**

- Only in an attempt that you started: Connect, Try now, Test or Install. Opening the app doesn't count.
- When the connection is lost, the app connects again with the answers it has in memory. If something is missing, it ends that attempt, shows "Needs your password" on that server, and doesn't try again by itself.
- A kept answer is given once in each attempt. If it was wrong, the app forgets it and asks you.
- `ssh` asks for a password three times. Then the attempt is over, and only you can start another. So the app can't lock an account by itself.
- **Cancel ends `ssh`.** Closing only the question isn't enough: `ssh` would send an empty password, which counts as a failed login.

**Where answers are kept**

- **In memory,** until the app closes. They belong to the address with its jumps and to the exact question. So Test, Install and Connect ask once, and another address never gets them. Only passwords and passphrases are kept. For questions from another machine, that means only those that just say "Password:".
- **In the keychain,** if you choose it, and only after the login worked and the server is saved. Removing the server, changing its address, or **Forget password** in its form deletes it. So does an answer that was wrong. The passphrase of a key that several servers use goes with the last of them.

| System | How |
|---|---|
| macOS | The system's own functions for the keychain. Not the `security` command: it can take a password through its input, but then every program of yours could read it back without a question. That includes commands that a model runs |
| Linux | `secret-tool`, which reads the password from its input. Without it, or without a keychain service, the choice isn't shown. There, your other programs can read an open keychain |

The app notes in `app/logins.json` for which machines it keeps something, without the passwords. So it finds its entries again, and asks the keychain only for what is there. If the keychain doesn't take or give up something, the app says so.

When the app connects by itself, macOS isn't let ask you anything. If the entry can't be read without that, the server shows "Needs your password", and **Log in…** lets macOS ask. While its question is open, other servers go on. If you close the app meanwhile, it ends once you have answered.

On a Mac, our builds aren't signed yet. So macOS will probably ask again after each new version whether BloodyHarness may use the entry.

**A setting for this computer:** "Ask me here for passwords", on by default. If it is off, `ssh` gets `BatchMode=yes` and asks nothing, as before, and the app forgets what it kept in memory. What is in the keychain stays there, unused, until you remove it in the server's form.

**Safety**

- The answer goes from the app through the socket to `ssh`, and nowhere else. The type that holds it can't be printed, so it can't get into a log or an error by accident. Only the path of the socket is in a variable.
- There is one socket for as long as the app runs, in a folder in `/tmp` that only you can open. It answers only while a login is under way. Whoever asks must know the secret of that login, which is new for each `ssh` and ends with it. The system must also say that it was started by that same `ssh`. A program that only claims so is refused, also when a process number was used again.
- A kept password is given once for each login, and only for a question with exactly the same words. A passphrase is given once to each `ssh` of the login, since several may need the same key.
- What this can't stop is in [decision 0012](../decisions/0012-system-ssh.md).
- The password isn't overwritten in memory after use. Copies may stay there until the app closes.

**What needs changes**

| Where | What |
|---|---|
| `protocol` | A question and its answer in `Servers`, "Needs your answer" as a problem, forgetting an answer, the setting |
| `client` | The socket, who may ask, reading what `ssh` asks, memory, attempts with and without you |
| `server` | Its program as `SSH_ASKPASS`, recognised by the variable. It starts nothing else then |
| `system`, `client`, `desktop` | The keychain: macOS in C, `secret-tool`, and which of them it is |
| `store` | `app/logins.json` |
| `app` | The question on the server's page and in the form, the state in the menu, Forget password |

**Steps:** the way from `ssh` to the app and back, the fingerprint of a new machine and the key file come together. Then the keychain, Mac first.

**Tests**

| With | What |
|---|---|
| Real `ssh` and `sshd` on this computer | A key with a passphrase, at the last machine and at a jump: right, wrong, skipped, cancelled. A new host key: yes and no, with a `known_hosts` file of the test |
| A pretend `ssh` in front of a real one | The whole first connection in the app's screens: an address, the fingerprint, a wrong and a right password, installing, a folder there, a reply, a harness that only the login shell finds. Then a restart with **Log in…** |
| A pretend `ssh` that starts the real asking program | Passwords, codes, three wrong ones, a jump that pretends to be another machine, long and strange texts, a time limit, an old version |
| A pretend keychain | Keeping, forgetting, a no from the system. `secret-tool` as a pretend program |
| All of them | The password is in no file, argument, variable, log or error |

`sshd` can only check a password as administrator, so these are for you to try: a real password login, a real one-time code, the Mac's keychain with its question after an update, a Linux keychain, and a security key.

**Left out for now:** one shared connection for Test, Install and Connect. Without it, a machine that wants a code asks for one each time, about three or four times until the first thread. OpenSSH can share a connection (`ControlMaster`), but then we must look after that process. Worth it if you have such machines.

### Accounts and keys

Each server has its own accounts, models and keys, in its own files. Settings always names the server they belong to.

- **Add my accounts from...**, which is [left out for now](#left-out-for-now), copies the settings of an account from another server but not its key, because keys never come back out. You enter the key again.
- A key you enter goes through SSH to that machine's `secrets.json`. The app says that administrators of that machine can read it.
- Environment variables and sign-in commands are those of the remote machine, and `localhost` means that machine too.

### What the user sees

The menu for switching servers is gone since there is [one list for all machines](one-list.md). **Machines**, at the bottom of the sidebar and in ⌘K, lists them all, with their settings, reports and address.

**Add a machine…** asks for a name, a host and optional jumps, with **Test** showing each step: reached, logged in, program found, versions match. Hosts from your SSH config aren't listed yet.

## Security

- The remote machine is trusted with what you do there: threads, keys and later projects. It is not trusted with your computer. Everything it sends is treated as data, with the existing size limits.
- `Command` runs on your computer, so it can only come from your own settings. Nothing a server, project or model sends can add or change a saved server.
- Text from `ssh` and from remote machines is shown as plain text, without control characters.
- No agent forwarding, no open ports, and no changes to your SSH files.
- The remote socket and files stay readable only by you, as they are locally.

## Left out for now

- **Add my accounts from...** The user decided on 2026-12-26 that [no key is copied](one-list.md#who-answers-on-a-new-machine).
- The quiet offer of a newer build when the protocol version is the same. An update is offered only when the server is too old to talk to.
- Hosts from your SSH config as suggestions.

## Not tested yet

- The program for Intel Macs. It is built, but was never started.
- A cloud machine and several jumps over a real network. The user has worked on a remote machine by hand, and it worked (reported on 2026-12-28). Our own tests ran on one Mac, with up to two jumps.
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
| Some Linux systems end all of a user's programs at logout, including our server | Before an installation, the app sees whether the machine does this (`KillUserProcesses` of systemd). Then it says so, with `loginctl enable-linger` to copy. After that command, `connect` starts the server through `systemd-run --user --scope`, because otherwise it would still belong to the login. Both were only tested with a pretend `loginctl` |
| The program for Intel Macs has never been started | An Intel Mac, or Rosetta |
| Waiting for a program woke the app 50 times a second for each remote server | Solved: `ssh` writes into a named pipe, which the client watches together with what the app sends. macOS reports what is written into such a pipe, but not that its last writer has closed it. So after something has arrived, the client looks again after 20 ms, and then ever less often, up to every 5 seconds. Without the program `mkfifo` it is as before. Not tried on Linux |
| A lost connection leaves a client counted on the server for a long time, so it doesn't go idle | Harmless on most machines. Measure on small ones |
| Our SSH options clash with someone's config | `Command` always works as a way out |

## Questions for you

1. **Which small devices matter to you?** Recommended: 64-bit only.
2. **Do you have machines that ask for one-time codes?** If so, we should add the shared connection early.
