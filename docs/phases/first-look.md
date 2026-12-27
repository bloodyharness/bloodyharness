# A first look at the app

Status: looked at, wording and order repaired, the rest waits for a decision.

Somebody who has never seen the app goes from the first start to the first question of a model, a harness and through all of Settings. This page says what got in the way, the worst first, each with a proposal.

How it was looked at: pictures of 46 screens from the pretend servers, set up as on Linux, and one walk with a real server, a pretend provider and the mock harness: first account, first reply, first project, `@`, first question, Changes, adding a harness, and Reports. No real window was clicked, so how it feels isn't judged here.

## Waits for a decision

1. **A new thread doesn't say how to work in a project.** The page asks "What are you working on?", but a thread without a project has no tools, and only Settings, Permissions says so. A newcomer asks for a change in the code, and the model can't open a file.
   *Proposal:* a choice "In: No project" below the title, with the projects and "Add a project…". Without one it says "This thread can't use your files".
2. **General is a store room.** It has replies, prompts, terminals, titles, instructions, files, prices, the server and the data folder, about three screens long. "On this computer" behind it is as long again, and has notifications, Git changes, the editor, SSH and more.
   *Proposal:* four pages instead of the two: **General** (replies, new threads, instructions, prompts, titles, long threads), **Files** (files in messages, `@`, the files panel, changes, editor, unsaved text), **Machines** (SSH, remembered lists, terminals), **Server** (when it stops, data folder, prices, damaged files). Notifications go to General.
3. **Some settings count at once and others need Save, on the same page.** On Terminals, "Ask before pasting" counts at once, while the fields above it wait for Save. Appearance and "On this computer" have no Save at all.
   *Proposal:* everything counts at once, and a field when it is left. Save stays only on forms that make something new, such as an account.
4. **Tools shows 14 numbers to everybody.** Most are limits that nobody changes, and "Folders looked through before an edit" means nothing to a user.
   *Proposal:* keep steps, times and secrets. The sizes go behind "Limits…", a page of its own, with one button for the defaults.
5. **"Normal" and "Ask" in the header don't say what they are.** A newcomer can't tell that one is how much is shown and the other what the model may do. With the panel open they are icons without words.
   *Proposal:* always the icon with the word: the eye with "Normal", the shield with "Ask".
6. **Three words for one thing: server, machine, computer.** The user has machines. That each runs a server matters only when it stops, is updated or can't be reached.
   *Proposal:* "machine" for the place and "this computer" for one's own everywhere, and "server" only on the Server page and in problems. Some of it is repaired, see below. What is left is mostly in messages of the server itself.
7. **On Linux there is no button to add a file to a message.** The app hides it there, because it has no dialog to choose files.
   *Proposal:* open our own folder list, which "Add a project" already has, with files in it.
8. **On Linux, the notifications are four lines that say "Off".** They look broken, and nothing can be done about them there.
   *Proposal:* one line, "Notifications only work on a Mac so far", without the four, until Linux has them.
9. **Three looks for on and off.** Accounts have a switch, "On this computer" has Yes and No as two buttons, and Machines has a tick beside a sentence that changes its words.
   *Proposal:* the switch everywhere, on the right of the line. That also makes the long pages about a third shorter.
10. **The same warning about harnesses comes three times.** Four lines of it stand above the list, again on the first page and, in amber, in the form.
    *Proposal:* only in the form, in two sentences and without the colour: "It runs with your rights and asks only what it wants to ask. This app's permissions don't hold it back."
11. **Headings stand closer to the text above than to their own.** On "On this computer" it is hard to see which explanation belongs to what.
    *Proposal:* 14 points more above every heading except the first.
12. **Times in Settings are in UTC.** "Synced 24 Dec 2025, 18:13 UTC" is wrong by hours for the user. The conversation already knows the local time.
    *Proposal:* the same clock there, and "today, 23:58" for today.
13. **Every hint repeats its label.** "Address (optional)", and in the field "Address (optional), such as https://…".
    *Proposal:* only the example in the field. Screen readers then need the label another way.
14. **A new thread in a project says only its path.**
    *Proposal:* a second line, "The model can read the files, and asks before it changes one or runs a command", in the words of the mode that counts.
15. **Seven tabs, and nothing to search.** A setting that one has seen once is hard to find again.
    *Proposal:* later, a search field that finds the lines of all pages. The palette (Ctrl+K) could offer them too.
16. **"Older" stands under every group, even when nothing else does.**
    *Proposal:* leave it out when a group has only one period.
17. **A saved prompt shows `<newline>` in the list.** It is there so that a command can't hide a line, but here it is the user's own text.
    *Proposal:* a space in the preview.
18. **Reports say 0 tokens when the provider counted none.** It looks as if nothing was used, while the speed beside it says "Not known".
    *Proposal:* "Not known" there too, when no request of those days was counted.

## Repaired

| Was | Is now |
|---|---|
| "Add a project…" opened "Open a folder", with "Open “name”" | "Add a project", with "Add “name”" |
| "Pick a model" beside "Choose a model" | "Choose a model" |
| "Use another harness", for somebody who has none | "Use a coding harness" |
| "Write a message, or / for a saved prompt…" kept `@` a secret | "Write a message, @ for a file, / for a saved prompt…", where `@` works |
| Ollama's address had `https://example.com/v1` as example, and "the server's own computer" | An address of Ollama, and "Leave this blank for Ollama's usual address" |
| A key "is stored on the server" | "on this computer", as harnesses said already |
| Theme "Same as the computer", font "The computer's own" | "System" and "Default" |
| "Updates our server here by itself" | "Updates BloodyHarness here by itself" |
| "Test connection" for accounts and "Test" for harnesses | "Test" |
| "Without 2 machines" in the archive | "2 machines are missing" |
| Terminals "on the server's computer" | "on this computer", or the machine's name |
| "Servers through SSH" | "Machines through SSH" |
| "On this computer" said only "Notifications are off here" | "Notifications, files, SSH" |
| General: damaged files at the very end, stopping the server far from when it stops | Damaged files first, "More settings" as a heading of its own, then new threads, instructions, files, prices, the server with its button to stop, and the data folder last |

## What was fine

The way from the first account to the first message: the model list opens by itself, and the page names the model that will answer. The empty pages of prompts, terminals, reports and Changes without Git. The question of a model says what it wants, why it asks, and what each answer does.

## Not looked at

A real window, on a Mac or on Linux. PDF files, whose pages need the app's own helper. A real harness, provider, second machine or container. The words that the server sends with an error.
