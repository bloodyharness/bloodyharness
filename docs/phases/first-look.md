# A first look at the app

Status: looked at, wording and order repaired, the rest waits for a decision.

Somebody who has never seen the app goes from the first start to the first question of a model, a harness and through all of Settings. This page says what got in the way, the worst first, each with a proposal.

How it was looked at: pictures of 46 screens from the pretend servers, set up as on Linux, and one walk with a real server, a pretend provider and the mock harness: first account, first reply, first project, `@`, first question, Changes, adding a harness, and Reports. No real window was clicked, so how it feels isn't judged here.

## Waits for a decision

The numbers are kept as the names the hashes use. Hash one (1, 5, 6, 8, 10–14, 16–18) is repaired, below. What waits:

2. **General is a store room.** It has replies, prompts, terminals, titles, instructions, files, prices, the server and the data folder, about three screens long. "On this computer" behind it is as long again, and has notifications, Git changes, the editor, SSH and more.
   *Proposal:* four pages instead of the two: **General** (replies, new threads, instructions, prompts, titles, long threads), **Files** (files in messages, `@`, the files panel, changes, editor, unsaved text), **Machines** (SSH, remembered lists, terminals), **Server** (when it stops, data folder, prices, damaged files). Notifications go to General.
3. **Some settings count at once and others need Save, on the same page.** On Terminals, "Ask before pasting" counts at once, while the fields above it wait for Save. Appearance and "On this computer" have no Save at all.
   *Proposal:* everything counts at once, and a field when it is left. Save stays only on forms that make something new, such as an account.
4. **Tools shows 14 numbers to everybody.** Most are limits that nobody changes, and "Folders looked through before an edit" means nothing to a user.
   *Proposal:* keep steps, times and secrets. The sizes go behind "Limits…", a page of its own, with one button for the defaults.
7. **On Linux there is no button to add a file to a message.** The app hides it there, because it has no dialog to choose files.
   *Proposal:* open our own folder list, which "Add a project" already has, with files in it. Goes into hash two if it fits, else a third.
9. **Three looks for on and off.** Accounts have a switch, "On this computer" has Yes and No as two buttons, and Machines has a tick beside a sentence that changes its words.
   *Proposal:* the switch everywhere, on the right of the line. That also makes the long pages about a third shorter.
15. **Seven tabs, and nothing to search.** A setting that one has seen once is hard to find again. **Later**, noted in `docs/next.md`.
    *Proposal:* a search field that finds the lines of all pages. The palette (Ctrl+K) could offer them too.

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
| (1) A new thread didn't say how to work in a project | The New thread page carries "In: No project", "This thread can't use your files." without one, and the mode's own words with one; choosing a project keeps the typed text |
| (5) "Normal" and "Ask" in the header were icons without words | Always the icon with its word: the eye with "Normal", the shield with "Ask" |
| (6) server / machine / computer mixed | "machine" for the place and "this computer" for one's own, through the app and the words the server itself sends; "server" only where the program is meant (stopped, versions, updates, the Server part of General) |
| (8) On Linux, notifications were four lines that said "Off" | One line, "Notifications only work on a Mac so far"; the switch and its icon show only on a Mac |
| (10) The harness warning came three times | Only in the form, two sentences, no amber: "It runs with your rights and asks only what it wants to ask. This app's permissions don't hold it back." (far: "on NAME with the rights of the server's user,") |
| (11) Headings stood closer to the text above than to their own | 14 points more above every heading but the first |
| (12) Times in Settings were in UTC | The conversation's clock, "today, 23:58" for today, "Dec 24, 18:13" otherwise, the year when it differs |
| (13) Every hint repeated its label | Only the example in the field; a screen reader still hears "label, hint" |
| (14) A new thread in a project said only its path | A second line in the words of the mode that counts |
| (16) "Older" stood under every group, even alone | Left out when even the first thread of the list is already older |
| (17) A saved prompt showed `<newline>` in the list | A space in the preview, while the stored text keeps its guard |
| (18) Reports said 0 tokens when the provider counted none | "Tokens not known" and "–", as the speed beside it already said |

## What was fine

The way from the first account to the first message: the model list opens by itself, and the page names the model that will answer. The empty pages of prompts, terminals, reports and Changes without Git. The question of a model says what it wants, why it asks, and what each answer does.

## Not looked at

A real window, on a Mac or on Linux. PDF files, whose pages need the app's own helper. A real harness, provider, second machine or container. The words that the server sends with an error.
