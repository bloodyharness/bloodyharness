# Updates

Status: a proposal, 2026-12-26. Nothing of it is built. Updating our own server by itself is step 3 of the one list for all machines and is built there. This page shows it.

## Goal

One page says for every machine which version of our server and of each harness is there, which one is the newest, and updates a harness after a click. The user sees the exact command before it runs. We never copy keys or logins, and never install a harness that isn't there.

## The page

**Settings > Updates**, one page for all machines:

```
Updates                                     [Check now]   [Update all…]
Checked today at 14:05

This computer
  BloodyHarness server    0.1.0                Up to date
  Claude Code             2.1.300 → 2.1.323    [Update…]
  OpenCode                2.6.3 → 2.6.7        [Update…]
  Goose                   1.64.0               Up to date

build-box
  BloodyHarness server    0.0.9 → 0.1.0        Will be updated when its work is done
  Codex                   0.179.0 → 0.180.0    Works in 1 thread    [Update…]
  Mine                    1.2                  Newest version not known

pi                        Not connected        [Connect]
```

- **Update…** opens the question: the machine, the program's full path, both versions, and the command exactly as it will run. Only the button there starts it.
- **Update all…** opens the same question with every command, grouped by machine, each with a check mark that can be taken away. Below it stands what is left out and why: not connected, works at the moment, needs an administrator, no known command.
- **While it runs,** the row shows its state, and its output can be opened. Afterwards it says "2.6.3 → 2.6.7", or that it failed, with the end of the output. Test runs then by itself. It asks no model.
- **Entries that share a program** are one row. What counts is the program's real path.
- An old server that can't do this says "Update the server first".

## Which command

Decided by where the program really lies, after following its links. The server decides, not the app.

| It lies in | Command |
|---|---|
| A folder of Homebrew (`Cellar`, `Caskroom`) | `brew upgrade` with the name from that path |
| `node_modules/<package>` | `npm install -g <package>@latest`, with the `npm` beside that folder, so that it isn't another Node's |
| Anywhere else | The vendor's own update command, with the full path: `/Users/me/.local/bin/claude update` |
| A folder that we may not write to, such as one of `apt` | None. We say which program owns it, and that an administrator has to do it |

- **The vendor's own update commands** go into the table of known harnesses. Read so far:

| Harness | Command | Read in |
|---|---|---|
| Claude Code | `claude update` | [Its documentation](https://code.claude.com/docs/en/setup#update-manually). It follows the user's own release channel. With Homebrew it changes nothing, so the table above is needed |
| Codex | `codex update` | [Its source](https://github.com/openai/codex/blob/main/codex-rs/cli/src/main.rs). It fails when it can't tell how it was installed. It may restart Codex's own background server |
| GitHub Copilot | `copilot update` | [Its documentation](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference) |
| OpenCode | `opencode upgrade` | Only pages of others, about version 1. To be read in the source of version 2 |
| The others | Not read yet | Without one, there is a link to the vendor's page and no button |

- **Your own command:** each entry gets an optional field "Update command", for a company's own source or a harness that we don't know. It is shown and asked for like the others.

## How it runs

- **On the machine of the server,** as the user that the server runs as, with the folders that the server already searches. No `sudo`, no other user, no terminal, and nothing to type into: a command that asks something ends as failed, with its output.
- **The app never sends a command to run.** It sends which program, and the text of the command that the user saw. The server makes the command again and refuses if it is another one by now: "The command has changed. Look at it again."
- **Not while it works.** The server refuses as long as a thread uses the program. Idle programs of it are ended first. A message that is sent meanwhile waits until the update is over. A harness that the user started in a terminal can't be seen by us, and the question says so.
- **One after the other on each machine,** and machines at the same time. One that fails doesn't stop the others. Each has a time limit of 15 minutes, and **Stop** ends it with everything that it started.
- **There is no way back.** Vendors keep no old version for us. The question says it once.
- **The app may be closed.** The server finishes the update and keeps its result.

## Which version is there, and which is newest

- **Installed:** `<program> --version`, run by **Check now** and after an update. Before that, the page shows what the last Test said. It sends nothing to a model.
- **Newest:** two public sources, asked by this computer's server for all machines, so that no other machine has to ask:
  - the [list of the Agent Client Protocol](https://cdn.agentclientprotocol.com/registry/v1/latest/registry.json), one file with 46 harnesses and their versions. Whether its "antigravity-acp" has the version of `agy` has to be read first
  - npm's public list for Claude Code, Codex and Crush, which that file doesn't have itself
- **Nobody learns what is installed.** The requests are always the same four, whatever is there. They name no version, no machine and no user. Who runs those lists sees the network address and that somebody asks.
- **The list can be behind.** If the installed version is newer than "newest", it is up to date. If an update changes nothing, for example because Claude Code follows its stable channel, the row says "Its own command found nothing newer", which isn't a failure.
- **Update…** also stays reachable in the row's menu when no newer version is known.
- **Setting "Look for new versions":** **Only when I click** (default), **When I open this page**, or **Once a day**. The last one shows a dot at Settings, and never updates.

## Data

- A feature `updates`, so that older servers and apps go on working. Commands to look, to update and to stop, and one event for the progress.
- The table of known harnesses gets the update command and the names in the two sources.
- `HarnessEntry` gets the optional update command.
- Nothing secret is involved. Output is cleaned like that of a command, and an entry's hidden values are taken out. The update command doesn't get them in its environment.

## Tests

With pretend programs in temporary folders, never with a real update:

- The command for each place in the table, also through links, with spaces in the path, and in a folder that isn't ours.
- Nothing starts without a click, and never another command than the shown one.
- Refused while a thread works. A message sent during an update waits and then runs.
- An update that fails, asks a question, never ends, prints without an end, or removes the program.
- The four requests are the same with no harness and with all, against a pretend source. A source that is down, or that sends nonsense, costs only the "newest".
- Two machines at once, one of which loses its connection in the middle.

## Order

1. Server and protocol: versions, commands, running, with pretend programs.
2. The page with **Update…** for one machine and then all, and **Update all…**.
3. Newest versions and the setting.

## To decide

1. **When to look.** "Only when I click" is proposed. "When I open this page" would be handier, and tells the two sources a little more often that somebody asks.
2. **What to run for `claude` and `codex` from Homebrew or npm.** Proposed is the command of Homebrew or npm itself, because then the user sees what really runs.
