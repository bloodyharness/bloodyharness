# Containers as machines

Status: all steps are built, 2026-12-27, and tested with a pretend `docker`. The user tried containers by hand, here and on a remote machine, by 2026-12-28, and they worked. The [three trials](../testing-by-hand.md#new-containers) weren't reported one by one. When this page was written no Docker or Podman was at hand, so what their documentation doesn't say is marked "to try".

## Goal

In the user's words: "we should also consider containers as remote machine. we should be able to connect running containers."

A running container is added like a machine and then behaves like one: our server runs in it, and its projects stand in [the one list](one-list.md). It can run on this computer, or on any machine we reach through SSH, also behind jumps.

## What must never happen

- **We start, stop, unpause, change or recreate a container without a clear question.** Reading and `exec` are all that happens by itself, and only in containers that the user added.
- **We end up in another container** than the one that was meant, because it has the same name or half of it.
- **Threads disappear without a warning.** What is written into a container [goes when it is removed](https://docs.docker.com/engine/storage/).
- **We open or mount Docker's socket**, or ask for more rights than the user has.
- **We show or keep a container's environment.** Passwords and keys are often in it.
- **An older app installs our server on the machine around the container**, because it doesn't know what a container is.

## Decisions in short

| Question | Decision |
|---|---|
| How it is saved | A new kind of `Reach` that names the machine it runs on |
| How we get in | `docker exec -i`, run on that machine through the same `ssh` as today |
| Which programs | `docker` and `podman`. Any other that takes the same commands can be entered |
| Which container is meant | Compose project and service, or dev container folder, or name. Our choice by what it has, the user can change it |
| Recreated | We notice by its ID, say so, and ask before installing again |
| Where data goes | The container user's home, or a folder in a volume. We offer the volume first if there is one |
| Keys and harnesses | Those in the container. Nothing is copied |

## 1. How it is saved

```blood
enum Reach {
    Here
    Ssh { host, jumps, key }
    Command { program, args }
    Container {
        /// ID of the saved machine it runs on, "here" for this computer.
        machine: str
        /// Empty: `docker`, else `podman`, whichever is there.
        engine: str
        /// Before our own words, such as ["--context", "work"].
        args: Vec<str>
        which: Which
        /// Empty: the container's own user.
        user: str
        /// Holds `.bloodyharness`. Empty: the user's home.
        folder: str
    }
}
enum Which {
    Service { project, service, number }
    DevFolder { folder, config }
    Name { name }
    Id { id }
}
```

**Why not a field in `Ssh`.** An older app would leave out the field it doesn't know and connect to the machine itself. It would show that machine's threads under the container's name, and could install or update our server there. A kind it doesn't know makes it leave out the whole entry.

**What an older app does.** `load_servers` leaves the entry out and says that the list has a problem. When it saves the list, it first keeps the old file beside it. So nothing wrong happens, but its containers are gone from the list until that copy is put back. That can't be mended in versions that are already out. From step 1 on, an entry of a kind that the app doesn't know is kept and written back. A damaged one is still left out, with the old file kept beside the list.

**An older server** never sees any of this. `Reach` stays in the app's own file.

**Why the machine is named by its ID.** Its address, key file, jumps and login then have one place. Several containers of one machine share them, and a changed address changes them all.

- The machine must be this computer or one reached by SSH. A container in a container, or behind the user's own command, isn't offered. The own command still does that, as today.
- Removing a machine that has containers in the list says that the app can't get to them any more.
- **A machine that is only the way** to its containers needs no server of ours. It gets a switch "Only for its containers", which is on if it was added for one. Then the app doesn't install our server there, doesn't connect to it at the start, and doesn't show it in the list.

**What is run.** On this computer, `/bin/sh` runs the same script that goes through SSH, so there is one way to find, compare and enter a container:

```
ssh … box  exec /bin/sh -c '… exec docker exec -i <ID> /bin/sh -c "<our script>"'
```

The outer part is what we send today. The inner script's `"`, `$` and `` ` `` get a backslash, and our scripts have no backslash of their own. A login shell passes that on unchanged, `fish` too. Into this text go only: an ID of hex digits, a user, a program and arguments, each checked for harmless characters. A name or label only goes in as numbers, from which `printf` makes the text again.

## 2. Finding them

`ps` lists [only running containers](https://docs.docker.com/reference/cli/docker/container/ls/) unless `-a` is given; [Podman's too](https://docs.podman.io/en/latest/markdown/podman-ps.1.html). Both take a template with `--format` that can name `.ID`, `.Names`, `.Image`, `.State` and one label at a time with `.Label`. We ask for those only, with `--no-trunc` for whole IDs, and read at most 1 MiB and 500 containers.

After one is chosen, `inspect` with a [template](https://docs.docker.com/reference/cli/docker/inspect/) gives its user, its writable mounts, whether its file system is read-only and whether it has an init. **Never a whole `inspect`:** it has the environment in it.

**Finding the program.** Through SSH there is only a short `PATH`, and an app that is started from the Finder has one too. So we look with `command -v` and then in `/usr/local/bin`, `/opt/homebrew/bin`, `~/.orbstack/bin` and `/snap/bin` (to try). If both are there, the list has both, each with its program's name.

| | Speaks the same commands? | Source |
|---|---|---|
| Docker Desktop, Docker Engine | Yes | |
| Podman | Yes for `ps`, `exec`, `inspect`. The words of its errors differ | [podman-exec](https://docs.podman.io/en/latest/markdown/podman-exec.1.html) |
| OrbStack | Yes: it comes with the `docker` program and makes a context `orbstack` | [OrbStack](https://docs.orbstack.dev/docker/) |
| Colima | Yes: it needs the `docker` program. With containerd it is `colima nerdctl` | [Colima](https://github.com/abiosoft/colima) |
| nerdctl | `exec -i -u`, `ps --format --filter --no-trunc` and `inspect --format` are there. The fields of our template aren't confirmed, so it has to be entered by hand at first | [nerdctl](https://github.com/containerd/nerdctl/blob/main/docs/command-reference.md) |
| Kubernetes, LXC, Apple's `container` | Not part of this. The user's own command remains | |

**Which Docker.** The program itself decides: by its [active context](https://docs.docker.com/engine/manage-resources/contexts/), or by `DOCKER_HOST` and `DOCKER_CONTEXT`. We change nothing about that. Variables that are only set in the user's shell aren't there in an app from the Finder. For that there is the field for arguments, such as `--context work`.

**In the app.** "Add a project…" and **Machines** get one more way:

```
┌─ Where is it? ───────────────────────┐   ┌─ A container on [This computer ▾] ───┐
│  ▢ This computer                   › │   │ [Filter                            ] │
│  ▢ build-box                       › │   │  shop · api            node:22       │
│  ▢ api          on build-box       › │   │  shop · db             postgres:17   │
│  ─────────────────────────────────   │   │  website (dev container)             │
│  + Another machine…                › │   │  old-tests            Paused         │
│  + A container…                    › │   │                                      │
│                                      │   │ ▸ Program, user, how to find it again│
│                            [Cancel]  │   │ [Back]        [Look again]  [Cancel] │
└──────────────────────────────────────┘   └──────────────────────────────────────┘
```

A click on a container goes on at once, as with the machines. One that doesn't run can't be chosen: the app says so and leaves it alone. One that is in the list already opens.

Then come the same steps as for a machine: connecting, installing after a yes, choosing a folder. In the list, the project shows the container's name where a machine's name stands, and the tip says "Container on build-box".

If there is no such program, it isn't allowed to reach Docker, or Docker doesn't run, that is a problem of its own with a sentence, and the program's own words below it.

## 3. Which one is meant

A container that is recreated has a new ID. [`docker compose up` does that](https://docs.docker.com/reference/cli/docker/compose/up/) whenever the configuration or image has changed.

| It has | We save | Shown as |
|---|---|---|
| Compose's labels | Project, service and number: [`com.docker.compose.project`, `.service`, `.container-number`](https://github.com/docker/compose/blob/main/pkg/api/labels.go) | shop · api |
| Dev container labels | [`devcontainer.local_folder`, `devcontainer.config_file`](https://github.com/devcontainers/cli/blob/main/src/spec-node/singleContainer.ts) | website |
| Neither | Its name | old-tests |

- "How to find it again" can also be the name or the ID. With the ID, a recreated container is gone.
- One-time containers of `docker compose run` have the label `com.docker.compose.oneoff` and are saved by name.
- The dev container labels are in the source of its tool, not in the [specification](https://containers.dev/implementors/spec/). They could change; then the name is left.
- **We compare ourselves, whole and exactly.** Docker's filter `name` [matches parts of a name](https://docs.docker.com/reference/cli/docker/container/ls/), Podman's is a [regular expression](https://docs.podman.io/en/latest/markdown/podman-ps.1.html).
- Each connection looks the ID up first and uses only that ID. If two match, we connect to neither and say so.

| State | What the list shows | Button |
|---|---|---|
| Runs, same ID as last time | Nothing special | |
| Runs, new ID, our server and data are there (a volume) | Nothing special | |
| Runs, new ID, our server isn't there | "Was made anew", with the known list. The question says "Our server and its threads aren't in the new one" | Install again… |
| Runs, new ID, our server is there, but its threads aren't | A notice: "shop · api was made anew. Its threads aren't in the new one." | |
| Paused | "Paused" | |
| Stopped | "Stopped", with the known list | Start… |
| Not there | "Not there now", with the known list | What to do…, then Find it again… or Remove… |
| The machine around it isn't there | As for a machine today, once for all its containers | |

**Between the question and the installation** the container may be made anew too. We install only into the ID that the question was about, and otherwise say so and ask again.

**A question never becomes one about something else.** Start, Install, Update, Remove and saving a changed server carry the way to the server that was on screen, and Start and Install also the container's ID. The client compares both with the list on disk and with what the engine says now, and otherwise does nothing. If the list changes under an open question, by another window for example, the question closes and a notice says so.

The app notes the last ID in `.bloodyharness/app/containers/<server's ID>` on this computer, after a connection or an installation that the user wanted. An installation adds how our folder was mounted there: `volume`, `shared` or `inside`. It looks again when the user asks or a connection ends, at the pace it has for machines. It doesn't watch Docker.

**"Install again without asking" means the same place again.** If our folder isn't mounted in the new container as it was in the old one, nothing is installed. The list says "Was made anew", and the question says "The folder that you chose isn't mounted in it as before." Where the app doesn't know how it was mounted, only a volume goes without a question.

We say "aren't in the new one" and not "went with the old one": a volume that wasn't mounted again still has them.

A problem with the machine around several containers has one row in the list that asks the user for something. Once one of them is connected, the others are tried again.

`docker exec` on a paused container [fails](https://docs.docker.com/reference/cli/docker/container/exec/), and we don't offer to unpause it. "Start…" asks: "Start this container? shop · api on build-box. Its own program starts with it." If it has another ID than the last time, it adds: "It was made anew since the last time." Only that yes sends a start, of the ID that was found before the question, and only if it still has the name or labels and is stopped. If another one has its place by then, the app says "shop was made anew meanwhile" and starts nothing. If it can't be started, Docker's own words are shown.

## 4. Our server inside

**It is installed as on a machine today:** ask for the system, send the program through standard input, check it, run it once, then put it in its place. `docker cp` isn't needed. It would also [make the files root's](https://docs.docker.com/reference/cli/docker/container/cp/).

| | What we do |
|---|---|
| System | `uname` inside. A container on a Mac is Linux. We have programs for arm64 and x86-64 |
| libc | None is needed: our Linux servers are linked statically with musl. So Debian and Alpine take the same program |
| No shell (distroless, scratch) | Not possible. Our script and the models' commands need `/bin/sh`. We say so before anything is sent |
| Another user than root | The default is the container's own user. The [`remoteUser`](https://containers.dev/implementors/spec/) of a dev container is offered instead, and shown in the list. Only that name is read out of its settings, on the machine itself, since they may have secrets. The field "User" takes any other |
| No home, or none that can be written | Docker [sets `HOME` by the user](https://docs.docker.com/engine/containers/run/), but the folder may not exist or belong to root. We test by writing, and then ask for a folder |
| [Read-only file system](https://docs.docker.com/reference/cli/docker/container/run/) | Only a writable volume works, and we offer those. A `tmpfs` is [empty after each stop](https://docs.docker.com/engine/storage/), so it isn't offered by itself |
| Folder that lets no program run (`noexec`) | The trial run fails, and we say that this folder can't hold programs |
| No certificates | Our server reads the system's, such as `/etc/ssl/certs/ca-certificates.crt`. Small images often have none, and then no provider can be reached. We look for them and say so before installing. The user has to add the package `ca-certificates` |
| Windows containers | Not possible |

**Where its data goes.** `folder` holds `.bloodyharness`, with the program, settings, keys and threads. The server needs a small change for that: a variable `BLOODYHARNESS_HOME` for our own folder only. `HOME` stays as it is, or the harnesses wouldn't find their logins.

Before installing, one question says everything that matters:

```
┌─ Install in shop · api? ─────────────────────────┐
│ It runs Linux on arm64. 5.0 MB go to             │
│                                                  │
│  (•) /data, a volume. Threads stay when the      │
│      container is made anew.                     │
│  ( ) /root, in the container. Threads, settings  │
│      and keys are lost when it is removed or     │
│      made anew.                                  │
│  ( ) Another folder…                             │
│                                                  │
│ ! No certificates here: providers can't be       │
│   reached until "ca-certificates" is installed.  │
│                            [Cancel]  [Install]   │
└──────────────────────────────────────────────────┘
```

- **If there is a volume and the user has chosen a place without one, the first "Install" doesn't install.** It says what would be lost and puts the keyboard on the volume. Only a second "Install anyway" does. Enter alone never installs there.
- Without a volume, the second choice is the only one, and the sentence stays. We never add a volume: that needs a new container.
- A volume whose path in the container has a space or another character that our script can't take isn't offered, and the question doesn't say so.
- Volumes [keep their data](https://docs.docker.com/engine/storage/) when a container is removed. A folder of the host (a bind mount) does too, but our files would then lie among the user's own, perhaps in a repository. It is offered below the volumes, with its path on the host.
- A volume that two containers share would have two servers on one folder. The lock lets only one win if the lock reaches across containers (to try). So the question says it when a container of our list on the same machine has it too, and offers another volume first. Only containers in our list are looked at.

**Updates** work as on a machine, with the same switch, and go to the same folder.

## 5. The server outlives a cut connection

**Three ends have to be kept apart.**

- **The connection ends.** Our server is started by the bridge in a session of its own, without any of the bridge's streams, as on a machine. So it shouldn't end with `exec` (to try, with both programs). **Until that was seen with a real one, the app promises nothing about it:** no text says that replies in a container go on after a cut.
- **The bridge may stay behind.** If the `docker exec` program is killed, what it started [keeps running](https://github.com/moby/moby/issues/9098); that report has been open since 2014. The bridge ends when its input ends. Whether that reaches it if the line breaks isn't documented (to try). A bridge that stays counts as a client, so the server would never end after being idle. The remedy is to have the server drop clients that haven't sent a sign of life for a while. That needs a small change to the protocol, and we build it only if the trial shows that bridges stay.
- **The container ends.** `exec` runs [only while the container's first program does](https://docs.docker.com/reference/cli/docker/container/exec/), and isn't started again with it. On `docker stop`, only [that first program gets the polite signal](https://docs.docker.com/reference/cli/docker/container/stop/). When it ends, the kernel [kills all others at once](https://man7.org/linux/man-pages/man7/pid_namespaces.7.html). So our server can't finish. A reply that is under way is lost as after a crash: what was saved stays, and the thread opens again. Nothing of ours keeps a container alive.

**Left-over processes.** A process whose parent has ended belongs to the container's first program. If that isn't an init, it may never collect the ended ones, and each stays in the process list as a "zombie". That would be one for each time our server ends, plus what the models' commands leave behind. [`--init`](https://docs.docker.com/reference/cli/docker/container/run/) is the remedy, and [Podman's default is without](https://docs.podman.io/en/latest/markdown/podman-run.1.html) as well. We can't add it to a running container. So:

- The question before installing says "It has no init. Ended programs may stay in its process list until it restarts." It is a note, not a warning.
- If the count matters in practice, the server can be started with `docker exec -d`. Its parent then lies outside of the container. That stays in reserve, because the bridge would have two ways to start a server.

`loginctl` and `systemd-run` don't matter here, and the existing look finds that out by itself.

## 6. Keys and harnesses

As with machines, nothing is copied, neither from this computer nor from the machine around the container.

- Models, accounts and settings are those of the server in the container.
- Harnesses are those installed and logged in there. Their logins are in the container user's home and are lost with it too. The page **Harnesses** says so in a container without a volume there.
- `docker exec` passes on the variables the container was made with. If a provider's key is among them, our server treats it as on any machine.
- We don't add variables with `-e`: they could be read in the process list.

## 7. Safety

**Whoever may use Docker's socket is as good as root on that machine.** Docker says that [only trusted users should control it](https://docs.docker.com/engine/security/), and that its group [grants root-level privileges](https://docs.docker.com/engine/install/linux-postinstall/). Podman without root gives [the rights of that user](https://docs.podman.io/en/latest/markdown/podman-system-service.1.html).

- We run the user's own `docker` with the user's own rights, and never `sudo`. If it isn't allowed, we show its words. We don't advise joining the `docker` group without saying what that means.
- Only the user's app asks for any of this. No server, model or container can make it run `docker`. A model with a terminal on that machine could always do so, and the permission questions cover that as today.
- **A container isn't a safe cage because we work in it.** A mounted folder is the real one, and a mounted socket leads out. If Docker's socket is among the mounts, or a folder that has it, the question before installing says so.
- What the engine says and what is printed inside are kept apart: after the word that marks the way in, nothing counts as said by the engine.
- Everything a container answers is foreign: names, labels, and what its programs print. It is checked, shortened and shown as plain text, as with machines.
- We use neither `--privileged` nor root. "User" is empty unless the user fills it in, or the maker of a dev container named one.

## Settings

| Setting | Where | Default |
|---|---|---|
| Program and its arguments | Each container | Found by itself, none |
| How to find it again | Each container | By what it has |
| User | Each container | The `remoteUser` of a dev container, else the container's own |
| Folder for our data | Each container | A volume if there is one, else home. Always asked |
| Connects when the app starts | Each container, as for machines | On |
| Updates our server there by itself | Each container, as for machines | On |
| Install again without asking when it was made anew | Each container | Off |
| Only for its containers | Each machine | On if added for one |

## 8. Tests

With a pretend `docker`, as there is a pretend `ssh`. Nothing is installed. No variable is needed for it: the script looks in `PATH` first.

It is `packages/client/fake-docker.pl`, with a folder for each container, holding its labels, mounts, state and a home. `ps` and `inspect` answer from that. `exec` checks the ID and runs the rest on this Mac with that folder as `HOME`. So the real server, bridge and installer run in the end-to-end tests. Inside the pretend `ssh` it gives the way through a machine.

| To prove | How |
|---|---|
| Quoting through SSH | The whole script arrives unchanged through `sh`, `bash`, `zsh`, and `fish` where there is one |
| An old app | The new file read by today's `read_servers`: the entry is left out, the others stay |
| Never the wrong one | `api` beside `api-2`, two matches, a new ID with the same name |
| Never by itself | The script notes each word it was called with. Only `ps`, `inspect` and `exec` may be there |
| No environment | `inspect` without a template fails the test |
| Each problem | No program, no rights, Docker not running, paused, stopped, no shell, read-only, no certificates |
| A cut line | The pretend program is killed: the server goes on, the bridge is gone |

**Only a real one shows** the rest. The first, second and fourth decide whether containers may be called ready. Their exact commands are in [testing by hand](../testing-by-hand.md#new-containers):

1. A Debian and an Alpine container on this Mac: add, install, chat, close the app, open it again.
2. Kill the `docker exec` program and break the network of a machine. Then see in the container with `ps` whether the server is there and the bridge is gone. The same with Podman.
3. `docker compose up --force-recreate`, once with a volume and once without.
4. A container on a Linux machine, over SSH and behind a jump.
5. `docker stop` during a reply, then start it again.
6. After ten connections with an idle server in between: how many zombies there are, without and with `--init`.

## Steps

Steps 2 to 4 are one release for the user, since a container without our server is of no use.

1. **Before anything else:** entries of the list that only a newer app knows are kept and written back. This goes out one release earlier, so that a step back to the version before loses nothing.
2. **The way in:** the new `Reach`, the commands and problems, the pretend `docker`. A container can be entered by name.
3. **Finding and adding:** the list, the dialog, containers in the one list, "Only for its containers".
4. **Installing:** the question with the folder, `BLOODYHARNESS_HOME`, user, certificates, read-only.
5. **Made anew, stopped, gone:** the states above.
6. **Start…** with its question. Last, because it is the only step that changes a container.

Not planned: making or removing containers, changing images, watching logs, Kubernetes.
