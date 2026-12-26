# Updates

Status: built, 2026-12-26, with pretend programs. None of the real update commands was ever run by us, and the two public lists were never asked by a server of ours. Our own server updates itself, see [one list for all machines](one-list.md#keeping-our-server-up-to-date). This page shows its state, and its button leads to the question that Machines asks, too.

## Goal

One page says for every machine which version of our server and of each harness is there, which one is the newest, and updates a harness after a click. The user sees the exact command before it runs. We never copy keys or logins, and never install a harness that isn't there.

## The page

**Settings > Updates**, one page for all machines:

```
[Check now] [Update all…]
Looked for new versions 26 Dec 2026, 08:20 UTC

This computer
  BloodyHarness server    0.1.0 (build 412), came with this app
  Claude Code             2.1.300 → 2.1.323    [Update…]
  Goose                   1.64.0, up to date   [Update…]

build-box
  BloodyHarness server    0.1.0 (build 412), up to date
  Codex                   0.179.0 → 0.180.0    [Update…]
  It works in 1 thread now, so it can't be updated.
  Mine                    Version not known
  We don't know how it is updated. You can write the command into its settings.

old-box
  BloodyHarness server    0.1.0 (build 398) → 0.1.0 (build 412)  [Update…]

lab
  BloodyHarness server    Will be updated when its work is done  [Update now…]

pi
  BloodyHarness server    Not connected        [Connect]
```

- **Update…** opens the question: the machine, the program's full path, both versions, and the command exactly as it will run. Only the button there starts it.
- **Update all…** opens the same question with every command, grouped by machine, each with a button to leave it out. Below it stands what is left out and why: not connected, works at the moment, needs an administrator, no known command.
- **While it runs,** the row shows its state, without its output. Afterwards it says "2.6.3 → 2.6.7", or that it failed, and the end of the output can be opened. Test runs then by itself. It asks no model.
- **Entries that share a program** are one row. What counts is the program's real path.
- An old server that can't do this says "Update the server first".

## Which command

Decided by where the program really lies, after following its links. The server decides, not the app.

| It lies in | Command |
|---|---|
| A folder of Homebrew (`Cellar`, `Caskroom`) | `brew upgrade` with the name from that path |
| `node_modules/<package>` | `npm install -g <package>@latest`, with the `npm` beside that folder, so that it isn't another Node's |
| Bun's global folder | `bun add -g <package>@latest`, with the `bun` there |
| Volta, mise, pnpm, or a project's own `node_modules` | None. We say what it came with |
| Anywhere else | The vendor's own update command, with the full path: `/Users/me/.local/bin/claude update` |
| A folder that we may not write to, such as one of `apt` | None. We say that only an administrator can change it |

- **The vendor's own update commands** go into the table of known harnesses. Read so far:

| Harness | Command | Read in |
|---|---|---|
| Claude Code | `claude update` | [Its documentation](https://code.claude.com/docs/en/setup#update-manually). It follows the user's own release channel. With Homebrew it changes nothing, so the table above is needed |
| Codex | `codex update` | [Its source](https://github.com/openai/codex/blob/main/codex-rs/cli/src/main.rs). It fails when it can't tell how it was installed. It may restart Codex's own background server |
| GitHub Copilot | `copilot update` | [Its documentation](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference) |
| OpenCode | `opencode upgrade` | [Its source](https://github.com/anomalyco/opencode/blob/v2.6.3/packages/cli/src/services/updater.ts), version 2.6.3. See below |
| Antigravity | `agy update` | [Its documentation](https://antigravity.google/docs/cli/reference). It also updates itself while it is used |
| Goose | `goose update` | [Its documentation](https://github.com/block/goose/blob/main/documentation/docs/guides/updating-goose.md) and source. It checks where the download comes from before it replaces itself |
| Grok Build | `grok update` | [Its documentation](https://docs.grok.com/build/cli/reference) |
| Droid | `droid update` | [Its documentation](https://docs.factory.com/reference/cli-reference). Refuses when it came with npm, where the table above is used |
| Qwen Code | `qwen update` | [Its source](https://github.com/QwenLM/qwen-code/blob/main/packages/cli/src/commands/update.ts). Works for its own installer. Otherwise it only prints what to do |
| Kimi Code | `kimi upgrade --yes` | [Its source](https://github.com/MoonshotAI/kimi-code/blob/main/apps/kimi-code/src/cli/sub/upgrade.ts). Without `--yes` and a terminal it only prints a command, and still ends as if all were well |
| Gemini CLI, Cline, Crush | None | They come with npm or Homebrew, so the table above is enough. Cline's own command does the same |
| Mistral Vibe | None | It offers updates in its own window. We found no command |
| Cursor | None | Only seen in search results (`agent update`), because its pages now lead to Grok Build |

None of these was ever run by us. Without a command, there is a link to the vendor's page and no button.

**OpenCode,** which lies in `~/.opencode/bin` on this Mac:

- It finds out by itself how it was installed. In that folder it downloads the vendor's installer and runs it with `--no-modify-path`, so no shell file changes. It needs `bash` and `curl`, asks nothing, and ends with a status other than 0 when it fails.
- **From npm or Bun, its own command is used too, and not `npm install`.** Its command allows the package to run its own install script, which npm may otherwise block, and handles that its name has changed before. It takes the npm of the same folder, and checks afterwards that this very copy changed. From Homebrew it stays `brew upgrade`, which its own command would run as well. The question shows the command and says "It came with npm, and its own command uses that". Agreed by the coordinator, 26 December 2026.
- With Volta or mise it refuses, because those note the version themselves. We say so without a command.
- It tells its vendor the installed version when it asks for the newest one. That is OpenCode's own request, and only after the click.
- An OpenCode background server that the user started keeps the old version until OpenCode is started again.

- **Your own command:** each entry gets an optional field "Update command", for a company's own source or a harness that we don't know. It is shown and asked for like the others. An older app that saves the entry leaves the field out, and then the server keeps it.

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
  - the [list of the Agent Client Protocol](https://cdn.agentclientprotocol.com/registry/v1/latest/registry.json), one file with 46 harnesses and their versions. It has only an adapter for Antigravity, so the newest version of that isn't known
  - npm's public list for Claude Code, Codex and Crush, which that file doesn't have itself
- **Nobody learns what is installed.** The requests are always the same four, whatever is there. They name no version, no machine and no user. Who runs those lists sees the network address and that somebody asks.
- **The list can be behind.** If the installed version is newer than "newest", it is up to date. If an update changes nothing, for example because Claude Code follows its stable channel, the row says "Its own command found nothing newer", which isn't a failure.
- **Update…** also stays when no newer version is known, only without the colour.
- **Setting "Look for new versions":** **When I open this page** (default, at most once a day while the app runs, unless you press **Check now**), **Only when I click**, or **Once a day**. The last one puts a small mark on Settings, never a question. None of them ever updates.
- **The addresses of both lists** are settings behind **Which lists…**, for a company with its own copy of npm's list. This computer's server keeps them.

## Data

- A feature `update-harnesses`, so that older servers and apps go on working. Commands to look, to update and to stop, and one event for the progress.
- The table of known harnesses gets the update command and the names in the two sources.
- `HarnessEntry` gets the optional update command.
- Nothing secret is involved. Output is cleaned like that of a command, and the update command doesn't get an entry's hidden values in its environment, so it can't print them.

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

## Decided

1. New versions are looked for when the page is opened. By the coordinator, 26 December 2026.
2. A program from Homebrew or npm is updated by that command itself, so that the user sees what really runs. By the coordinator, 26 December 2026.
