# A first look at the app

Status: looked at, wording and order repaired, the rest waits for a decision.

Somebody who has never seen the app goes from the first start to the first question of a model, a harness and through all of Settings. This page says what got in the way, the worst first, each with a proposal.

How it was looked at: pictures of 46 screens from the pretend servers, set up as on Linux, and one walk with a real server, a pretend provider and the mock harness: first account, first reply, first project, `@`, first question, Changes, adding a harness, and Reports. No real window was clicked, so how it feels isn't judged here.

## Waits for a decision

The numbers are kept as the names the hashes use. Hash one (1, 5, 6, 8, 10–14, 16–18) and hash two's first parts (3, 4, 9) are repaired, below. What waits:

2. **General is a store room.** It has replies, prompts, terminals, titles, instructions, files, prices, the server and the data folder, about three screens long. "On this computer" behind it is as long again, and has notifications, Git changes, the editor, SSH and more.
   *Proposal:* four pages instead of the two: **General** (replies, new threads, instructions, prompts, titles, long threads), **Files** (files in messages, `@`, the files panel, changes, editor, unsaved text), **Machines** (SSH, remembered lists, terminals), **Server** (when it stops, data folder, prices, damaged files). Notifications go to General.
   *For whoever builds it:*
   - The pages are `Page` and `Step` in `packages/app/settings/settings.blood`, drawn in `pages.blood` and `local.blood` (`alerts_page`, "On this computer"). The tabs are in `sheet.blood`.
   - All pages of the server's settings share their inputs: `shows_server` in `at_once.blood` names those pages, so a new one is added there. The data folder's field is asked about when it is left on the page that shows it (`has_typed`).
   - What the server keeps and what this computer keeps come together on one page. A page needs to say which of its settings are only for this computer, and "For: NAME" above it counts for the others.
   - `page_elsewhere` says which page another machine shows. `Go { to: .Alerts }` and the "Change…" lines of General need new places.
   - Two other changes need their place: what a project brings for harnesses goes with the harnesses and the permissions, and MCP servers are a line on Tools.
7. **On Linux there is no button to add a file to a message.** The app hides it there, because it has no dialog to choose files.
   *Proposal:* open our own folder list, which "Add a project" already has, with files in it.
   *For whoever builds it:* `chooses_files` in the app's state is what hides the button, and is only true on a Mac. The folder list knows only folders so far, so the server has to list files too, or the list is read by the app itself. That is the question to settle first: files in a message are read by the app on this computer, while "Add a project" shows folders of the machine that is chosen.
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
| (4) Tools showed 14 numbers to everybody | Steps, times and secrets stay; the sizes moved behind "Limits…", a page of its own with one button for the usual values |
| (9) Three looks for on and off (a switch, Yes/No buttons, a changing tick) | One switch on the right of the line everywhere: "On this computer", the Machines list with "Only for its containers", the look-up of prices, and accounts. Named lists of several alternatives stay as buttons, and so does "Keeps running after logout", which asks a question first |
| (3) Some settings counted at once and others needed Save, on the same page | Everything counts at once, see below. Save stays on forms whose parts belong together: an account, a harness, a saved prompt |

## When a setting counts

A choice counts at the click. Typed text counts with Enter, when its field is left, and when the page or the window closes. The code is in `packages/app/settings/at_once.blood`.

- **Text that is wrong** stays in its field with the reason, and isn't sent. The other fields still count. Leaving the page asks first. Closing the window doesn't: the text is lost.
- **What the server refuses:** text stays in its field with "Not saved" and the reason, and goes out again only with Enter, "Try again" or a change. A choice goes back, with the reason above the page.
- **When the connection is lost before the answer:** "Not known whether this was saved". Once the server is back, the page compares. If it has the text, the line goes; if not, there is "Try again". Nothing is sent again by itself.
- **Two windows:** the app sends what it started from too, and the server changes only what differs. If both changed the same setting, the later one counts. A list is one setting, and so are the permissions. An app that sends no start, such as an older one, still replaces everything.
- **The data folder** has a button of its own, "Use this folder", since a typing mistake there would move where everything is kept.
- **"Your own" price** counts once it has both numbers that it needs. Until then the last price that was right counts.
- **A list of one's own** of secret files or variables begins with the built-in one. An empty one would have given commands every variable at the click.
- **Keys and hidden values** never count by leaving their field.

## What was fine

The way from the first account to the first message: the model list opens by itself, and the page names the model that will answer. The empty pages of prompts, terminals, reports and Changes without Git. The question of a model says what it wants, why it asks, and what each answer does.

## Not looked at

A real window, on a Mac or on Linux. PDF files, whose pages need the app's own helper. A real harness, provider, second machine or container. The words that the server sends with an error.
