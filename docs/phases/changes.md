# Changes

Status: all steps are built, 2026-12-26.

## Goal

A tab beside Files and Terminal that shows everything that has changed in the project, whoever changed it: our own tools, any harness, a command, or you. It works the same on this computer and on another machine.

## What you see

**Changes** is a second tab at the top of the files panel, and has its own key (⇧⌘D) and entry in ⌘K. So it has the same place, size and "expand" as the files. Two buttons in it choose the list, each with its number of files, and the arrow at the top looks again:

- **All** (with Git): one row for each file with its name, folder, what happened to it and its lines, such as `parser.c  src  ● +12 –3`. The dot means that some of it is staged. A click opens the difference beside the list or in its place. "Show the file" leads to the file itself, which isn't read before.
- **This thread:** only what this thread's calls have changed, from what the cards already know. Each file lists its changes one by one, with ↑ and ↓.
- Without Git there is only the second list, and one line says why.

The name of a file on a card opens what that call changed. "Open" in the open card still opens the file.

**What we can't know is said.** Under "In this thread" stands, if it is so: "3 commands ran. What they changed isn't listed here." With Git, a button leads to all changes. A change is never credited to a command by guessing.

"All changes" compares the files **as they are now with the last commit** (`HEAD`). Staged or not makes no difference to what you see, and a staged file has a mark. New files that Git doesn't ignore are included.

## How Git is read

**We never start `git`.** `git status` and `git diff` can start programs that a project names in its own settings. `core.fsmonitor`, hooks, external differences and `textconv` can be turned off one by one. For `filter.<name>.clean` there is no such switch, and even `git status` can start it. So a project from a stranger could run something only because the panel is open.

Blood's `git` package (read in version 0.0.22) reads the index, commits and files itself. It starts nothing and writes nothing. It also works on a machine without Git.

**In a process of its own:** the server starts itself once more with a hidden option, as it does for watching over commands. That process reads, answers and ends. So a large or damaged repository can't take the server's memory or bring it down. It ends after 10 seconds. A repository whose index is over 64 MB, or whose pack indexes are over 128 MB together, is refused at the start, because the package loads those whole.

| Case | What we do |
|---|---|
| The project is a folder inside a repository | Only that folder is compared and shown |
| Linked worktrees | Work. Their `.git` leads out of the project, which is only read |
| Submodules and repositories inside | Listed as a repository if new, or if another commit of it is staged, and never looked into |
| Your own ignore file | Read, also from another place that your Git settings name. Settings that they include from other files aren't followed |
| Conflicts | Marked "Conflict", with the file as it is now |
| Renames | One deleted and one new file, at first |
| Sparse index, split index, `reftable` | Not read by the package. The tab says so, and shows the thread's list |

**A file is never called changed only because we don't run Git's filters.** Git turns some files into something else before it stores them. A file whose size and times are still those in the index is unchanged, and nothing else is asked. For the others, `.gitattributes` and Git's settings decide:

| The file | What we do |
|---|---|
| Kept by Git LFS | The commit has only a pointer, with the SHA-256 and size of the real file. We compare those, so the answer is exact. If it has changed, it is listed as "Kept by Git LFS", without a difference |
| Another `filter`, `ident` or `working-tree-encoding` | Listed apart as "Can't be compared", not as changed |
| Differs only in line ends, and `text`, `eol` or `core.autocrlf` says that Git converts them | Unchanged |
| Differs only in line ends, and nothing converts them | Changed, "only line ends" |
| Differs only in line ends, and the settings can't be read whole, for example because they include another file | "Can't be compared" |
| Only the right to be run differs, and `core.fileMode` is off | Unchanged |

The tests compare our list with real `git status --porcelain` on repositories that they make. On a copy of this project with six changed files it was the same, too. One difference is on purpose: `git status` lists a file whose size has changed even if only line ends differ that Git converts. `git diff` shows nothing for it, and we don't list it.

Measured on an Apple Silicon Mac under a load of about 15, from the start of the process to its end:

| | 10,000 files | 100,000 files |
|---|---|---|
| Nothing or 20 files changed | 0.06 to 0.08 s, 6 MB | 1.2 to 1.8 s, up to 27 MB |
| One difference | 0.01 s | 0.02 to 0.03 s |
| `git status`, to compare | 0.055 s | 0.5 s |

When every file has a new time, as after copying a folder, all have to be read: about 1 s for 10,000 files. After 4 seconds the list shows what is known by then and says how many files weren't compared. `git status` in a terminal notes the new times, and then the list is fast again.

The server grew by 0.46 MB on an Apple Silicon Mac, and by another 0.05 MB for the undo. With a repository of 10,000 files it takes 6.6 MB of memory while the list shows, and 6.9 MB after an undo.

## Staying up to date

Nothing is looked at while the tab is hidden. While it shows, the server sees each second whether it is time to look again:

- after a call, a reply, an undo, a save or anything else that is done to files in the app, in any thread of the project: at most once in 2 seconds, and the break is at least 5 times as long as the last look took;
- after a change of Git's own files (`index`, `HEAD` and the log of `HEAD`), whose times are read each second: with the same breaks;
- otherwise every 10 seconds, for changes by other programs, and with breaks of at least 50 times the last look.

One look runs at a time on a server, in a second process that ends after at most 10 seconds. An answer that is less than 2 seconds old serves other windows, too. The app is told only if something is different. The open difference also follows its own file, which is watched like any open file.

## Limits

- 2,000 files in the list, or fewer with very long paths, and a line below says how many more there are.
- Lines are counted for files up to 1 MB, and for at most 2 seconds in all. Other files have no numbers.
- A difference shows its first 1 MB. Files over 10 MB and files that aren't text only say so.

## Undo this file

"Undo this file…" is in the menu of a row and of the open file. It first shows the difference, and then always asks "Undo the changes to this file?", with what will be lost: "12 lines that were added go, and 3 that were removed come back." Nothing does this by itself, and no model can.

- It applies only to the version that you see. If the file has changed since, it does nothing, says so and shows the new difference.
- A copy of the present version goes into the Trash first. If that can't be done, nothing happens, and a second question says that nothing brings it back. The Trash doesn't know where the file was, so "Put Back" in the Finder doesn't lead there. Drag it out instead.
- A new file goes into the Trash. A deleted file comes back, with its folders. Without a Trash, a new file first gets a name of ours and is deleted only if it is still the one you saw, so that nothing goes that another program put there in the last moment. If the server ends in between, the file is still there as `NAME.being-deleted-1`.
- A file without the right to write is refused, and then no copy goes into the Trash.
- If the disk is full, the file stays as it is. That holds for saving, too. Where the text can only be written into the file that is there, the old text comes back when the writing fails. The copy in the Trash stays, and the message says that it is there.
- The text of the commit replaces the file in one step, as when a file is saved. Where the file has other names (hard links), those keep their text, as with Git. If it can't be replaced alone, nothing happens. The right to run it is set as Git has it. A file with CR LF keeps those where Git converts them.
- It isn't offered for links, conflicts, repositories, files that are too large to compare, and those that Git LFS or another program makes. Only Git can put these back.
- What is staged stays staged, since we don't write into `.git`.
- A file with unsaved text in the app is refused until you save or discard that.

In the thread's list, "Undo" stays what it is in the cards: it takes back one change of our own tools.

## Safety

- What you look at is yours alone. No model learns of it, and nothing goes into a message by itself.
- A secret file is listed, and its difference opens only on a click. Our own data is left out.
- Links are shown as links and never followed. Writing uses the same checks as saving a file.
- All paths, names and texts of a repository are foreign: hidden characters are shown as codes, and damaged data means "can't be read", never a crash.

## Settings

Under General, "On this computer":

| Setting | Default |
|---|---|
| The list starts with | All changes. Or: This thread |
| A file name on a card that changed it opens | The change. Or: The file |
| List new files that Git doesn't know yet | Yes |
| Unchanged lines around a change | 3. Or: 1, 10, 25 |
| Look for changes again | By itself. Or: After an agent's step, or When I click Look again |

## Protocol

A server with this names the feature `changes`. An app that doesn't find it hides "All changes" and keeps the thread's list, which needs no server.

- `Changes { new_files, again }` answers with the list or with why there is none. `again` asks for a new look.
- `Change { path, around }` answers with one difference and the version it is of.
- `Watch` can also name the changes. `FilesChanged` then says that they are different.
- `PutBack { path, version, for_good }` is the undo, for a server that names the feature `put-back`. It answers `Done`, or `NotDone` with `Changed` or `NoTrash`. Then nothing has happened. Only an error can mean that it isn't clear, and then says so.

The tools' part, `Tools.put_back`, is shared with the undo of what a harness changed. It can also keep the copy in a file of ours, from which the same call takes it back.

## Steps

1. **Reading:** the helper process with the list and one difference, tested against repositories that real `git` made and against damaged and hostile ones. Measured with 10,000 and 100,000 files.
2. **The tab "In this thread":** the app only, for every harness, also without Git.
3. **All changes:** protocol, server, list and difference, and staying up to date.
4. **The way in from the cards, and the settings.**
5. **Undo this file.**

Each step can be released by itself. Every button and key gets a test where it is drawn.

## Not planned here

Staging, commits, branches, and comparing with other commits. The terminal does that.
