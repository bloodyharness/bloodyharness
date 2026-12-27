# Files by name in a message

Status: built, 2026-12-26.

## Goal

Typing `@` in the message box offers the files and folders of the project, on whichever machine it is. The chosen one stands in the message as `@src/parser.c`, and every model or harness gets it in the form that it understands.

## The list

It stands where the list for `/` does, and works the same: ↑ and ↓, Enter or Tab to choose, a click, Escape to close. While you type, it finds files as the search of the files panel does, but only those that have the word as a whole or as the beginnings of their parts: `srcpar` finds `src/parser.c`. A looser likeness would make Enter choose a file for somebody who wrote `@Override`. A folder ends with `/`. Right after `@`, before any letter, it shows what is at the top of the project.

**When it opens.** Only when you type `@` yourself, and only:

- at the start of the text, or after a space, a line break, or one of `(`, `[`, `{`, `"`, `'`
- not inside code: between backticks, or in a block that begins with three
- in a thread with a project

So `me@example.org`, `types@2` and anything pasted never open it. A space closes it. With nothing found there is no list, and Enter sends as always, so a message with `@Override` goes as it is. After Escape, it stays away for this word, which is then only text.

`@Override`, typed outside of backticks, does open it, because nothing tells it from a name. If a file matches, the list is visible, and Escape or a space leaves the word as it is.

The list belongs to the message box. While you change a queued or an earlier message, names that are there stay, but `@` offers nothing.

## What a name is

The message remembers where in its text each chosen name begins, its path and whether it is a folder: `names: [{ at, path, folder }]` beside `text`. Nothing is guessed from the text later. An `@` that wasn't chosen is only text, for our own models and for how it looks. A change inside a name makes it text again, and so does a letter right behind it or before its `@`. A full stop behind it doesn't. Drafts, the queue, an edited message, a fork and each version of a conversation keep the names.

A path with a space or another unusual sign is written `@"my notes.txt"`.

The server checks each name: it has to stand in the text at that place, and the path has to stay inside the project by its spelling. One that doesn't is dropped, and the message is sent. At most 100 count.

## What is sent

| For | It gets | Known from |
|---|---|---|
| Our own models | The text as it is, and before it one line: `[The user named these files of the project: "src/parser.c", "src/lib/" (a folder).]` These words never change, see [decision 0011](../decisions/0011-history-only-grows.md) | |
| Claude Code | `@src/parser.c` in the text, its own form. It reads the file right away: up to 25,000 tokens of it, none over 256 KB, a picture as a picture, and the list of a folder. If files are attached too, they come before the text | [Reference files and directories](https://code.claude.com/docs/en/common-workflows.md) |
| OpenCode | The text, and `files` of its `prompt` with a `file:` address and the place in the text. It reads the file right away, up to 20 MB. A picture goes with its data, like an attached one | [Its OpenAPI description](https://opencode.ai/openapi.json) |
| Codex | The path in the text, without `@`. A picture goes along like an attached one | [Its schema](https://github.com/openai/codex/blob/main/codex-rs/app-server-protocol/schema/typescript/v2/UserInput.ts) has a `mention` with a path, but [the documentation](https://learn.chatgpt.com/docs/app-server.md) describes that only for apps (`app://`). So we don't use it for files |
| Other harnesses (ACP) | The text, and a `resource_link` for each name, which every agent has to take. If it takes pictures, a picture goes like an attached one | [Content](https://agentclientprotocol.com/protocol/content.md) |

**Our own models get only the path by default.** They read the file with their own tool, so they get the newest text, only as much as they need, and the usual questions are asked. If you want the content to go along (a setting), the server reads the file when the message is sent and attaches it as in [images and files](attachments.md). So it has the same limits, and the history keeps the text as it was then. A folder, a picture, a file that isn't text or is too large goes by its path.

**A harness does what it does in a terminal.** So Claude Code and OpenCode read a named file right away, and the list says so below the names: "Claude Code reads it right away". A setting turns that off. Then every harness gets only the paths, without `@` where it would mean something, and Claude Code's program gets `CLAUDE_CODE_DISABLE_FILE_MENTIONS=1`: from its version 2.1.299, it then doesn't read what is pasted with `@` either. OpenCode refuses a whole message if one of its files is gone or too large, so ours sends it once more without them.

**One way for all files.** The server makes one list for a harness (`HarnessTurn.files`): first what is attached, then what the text names, each file once. It is made anew whenever the message is sent, also for "Try again" and after a restart, so the harness gets the named files as they are then.

- **A picture** (PNG or JPEG) that is named goes in the same words and the same form as an attached one, with its path as its name. If the harness or its model can't see, or the picture is too large to send, only its path goes, and nothing is refused.
- **A PDF** goes by its path. Attached ones are refused for a harness.
- **Going on** with a reply that was stopped sends no file again, unless the harness has lost the conversation.

**Tried with the real Claude Code** (2.1.358, in a box without a network, with a pretend model): it looks for `@` and for a command such as `/review` only in the last block of text, so ours puts attached files before the text. In one text with the files, it would also read what an attached file happens to name with `@`, even a secret one. `@"b c.md"` works, also for a folder.

**Secret files.** The content of a chosen file whose name matches the secret patterns never goes along, whatever the settings say. Claude Code's documentation says that no `PreToolUse` hook runs for a file named with `@`. So a secret file goes to it by its path without `@`, to OpenCode without `files` and to others without a link, and the harness's own question comes before it is read. The list and the message say so: "asks first". This covers only names that you chose. An `@.env` that was pasted, or typed without choosing it, is Claude Code's to read, as in a terminal.

**From the queue,** a message goes with the files as they are when it is sent, not as they were when it was written. **An edited message** keeps its names, except those inside which something was changed.

## How it looks

In the message box and in the history a name has the colour of a link and no box around it, so that no line moves. In the history, a click opens the file in the files panel, or shows the folder in its tree. Copying, search and export have the plain text.

## When the file is gone

The message stays as it is: it is a record of what you wrote. We don't check in advance, and don't mark it.

- A click says that the file or folder isn't there any more.
- A model that reads it is told by its tool.
- With content, what was sent stays in the thread. If the file is gone before the message is sent, for example from the queue, only its path goes.
- After a move or a new name, the old path stays. We don't follow it.

## Settings

Under "General", "Files named with @":

| Setting | Default |
|---|---|
| Offer files when I type @ | On |
| Our own models get | Only the path. Or: the content too |
| Harnesses that can, read a named file right away | On |

They are kept with the server's settings, like the others on that page.

## Protocol

A new word in the list of what a server can do: `names`. It covers

- `names` in a message, a queued one and a draft, and in the commands that send, queue, edit and save them
- `folders` in `Find`, which adds folders and answers an empty text with the top of the project
- whether a found or named file is a secret one
- the settings

With an older server, `@` offers nothing and stays text. An older app ignores the field and shows the text. If it edits such a message, the names become text.

## Steps

1. Protocol, folders in `Find`, and the server's checks. Names in messages, the queue, drafts, edits and forks.
2. What is sent: our own models, then each harness. Tested with the pretend ones, because no real request is made.
3. The app: when the list opens, the list, the colour, the click, the settings. Every control is tested with mouse and keyboard where it is drawn.
4. End to end: choose a name, send, and look at what the pretend model gets, also after a restart, from the queue and with the file gone.

A name with a space goes to Claude Code as `@"my notes.txt"`. Its documentation doesn't say that, but it was tried.

Not in this: line numbers (`@file#L10`), files outside the project, and names of other things than files.
