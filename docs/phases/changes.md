# Changes

Status: being built, 2026-12-26. Reading a repository (step 1) works and has its tests, but nothing uses it yet.

## Goal

A tab beside Files and Terminal that shows everything that has changed in the project, whoever changed it: our own tools, any harness, a command, or you. It works the same on this computer and on another machine.

## What you see

**Changes** is a second tab at the top of the files panel, and has its own key (⇧⌘D) and entry in ⌘K. So it has the same place, size and "expand" as the files. The tab says how many files have changed.

- **All changes** (with Git): one row for each file with its name, folder, what happened to it and its lines, such as `parser.c  src  Changed  +12 −3`. A click opens the difference below or beside the list, drawn as in the cards. "Open the file" leads to the file itself.
- **In this thread:** only what this thread's calls have changed, from what the cards already know. Each file lists its changes one by one, with ↑ and ↓ as today.
- Without Git there is only the second list, and one line says why.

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

The server grew by 0.46 MB on an Apple Silicon Mac.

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

Not known yet: how fast the package is and what it adds to the server's size. Step 1 measures both before anything is built on it.

## Staying up to date

Nothing is looked at while the tab is hidden. While it shows, the server looks again

- when a call ends in this project, in any thread, or a file is saved or arranged in the app: at most once in 2 seconds;
- when Git's own files change (`index`, `HEAD`): these two are looked at once a second, as open files already are;
- otherwise every 10 seconds, for changes by other programs, and more rarely in a large project: the breaks are at least 50 times as long as the look took.

One look runs at a time on a server. It tells the app only if something is different.

## Limits

- 2,000 files in the list, then "and 1,234 more".
- Lines are counted for files up to 1 MB, and for at most 2 seconds in all. Other files have no numbers.
- A difference shows its first 1 MB. Files over 10 MB and files that aren't text only say so.

## Undo this file

The last step. It is in the menu of a row and always asks, with what will be lost: "Put parser.c back as in the last commit? 12 lines of yours or the agent's go." Nothing does this by itself, and no model can.

- It applies only to the version that you see. If the file has changed since, it does nothing and shows the new difference.
- The present version goes into the Trash first. If the machine has none, the question says that nothing brings it back.
- A new file goes into the Trash. A deleted file comes back.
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
| Start with | All changes. Or: In this thread |
| A file name on a card that changed it opens | Its changes. Or: The file |
| New files | Shown |
| Lines around a change | 3 |
| Look again by itself | Yes. Or: Only after a step of the agent, or Only when I press ↻ |

## Protocol

A server with this names the feature `changes`. An app that doesn't find it hides "All changes" and keeps the thread's list, which needs no server.

- `Changes { skip }` answers with the list, page by page, or with why there is none.
- `Change { path }` answers with one difference and the version it is of.
- `PutBack { path, version }` is the undo.
- `Watch` can also name the changes. `FilesChanged` then says that they are different.

## Steps

1. **Reading:** the helper process with the list and one difference, tested against repositories that real `git` made and against damaged and hostile ones. Measured with 10,000 and 100,000 files.
2. **The tab "In this thread":** the app only, for every harness, also without Git.
3. **All changes:** protocol, server, list and difference, and staying up to date.
4. **The way in from the cards, and the settings.**
5. **Undo this file.**

Each step can be released by itself. Every button and key gets a test where it is drawn.

## Not planned here

Staging, commits, branches, and comparing with other commits. The terminal does that.
