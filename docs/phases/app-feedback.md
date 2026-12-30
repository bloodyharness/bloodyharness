# The app after the first test by hand

Status: parts 1, 5 and most of the screens for 2 and 3 are built. What is left is in [where we stopped](../next.md). From the user's test on 2026-12-25. It is built beside [projects and tools](phase-3.md), in the order below.

Numbers in brackets are the user's points.

## 1. Window and sidebar

- [x] **Window buttons (1).** On macOS the close, minimise and maximise buttons lie over our content, and Blood expects the app to leave room. Leave a strip at the top of the sidebar, and of the main area while the sidebar is collapsed. The strip moves the window. Not needed in full screen or on Linux.
- [x] **Collapsing the sidebar (2).** A button in the top strip, and ⌘B, or Ctrl+B on Linux. The app remembers it.
- [x] **Shortcuts are shown on hover (2)**, on every button that has one, written the way the system does. The usual ones: ⌘N new thread, ⌘, settings.
- [x] **Order at the bottom (3).** The connection status first, then later buttons, then Settings at the very bottom.
- [x] **One line for all words.** Every row of the sidebar has two columns: an icon, a dot or an arrow, and then the words. The columns grow with the text. The actions look like the rows of threads.
- [x] **Our own icons**, in `packages/app/icons.blood`: lines on a grid of 16 by 16, drawn with `ui`'s canvas. So they are the same on macOS and Linux, in any size and colour. All signs come from there: arrows, ticks, crosses, stars and the handles of the queue. Fonts on Linux may lack those characters. `signed_button` puts an icon before or after the words of a button, or in their place. After every draw, the tests look through all texts for such characters, as on Linux. Only the names of keys on a Mac, and what others wrote, may have them.
- [x] **The sidebar's width can be dragged**, from 230 to 480 points, and leaves 380 for the rest. A double click resets it. It is kept on this computer, like the sizes of the other panels.
- [x] **Thread options (4)** open as a dropdown over the list, so that nothing moves. The same for projects, and for a right-click.
- [x] **New threads keep the model (8).** The first that exists counts: the open thread's model, the model of the newest thread, the default in Settings, the first model in the list.

## 2. Messages

- [x] **Your messages are on the right (7)**, in a bubble with room to its left. Replies use the full width.
- [x] **Buttons below a message (6)**, not above: copy, regenerate, versions, like, dislike, fork, numbers. For your own messages: copy and edit. They show on hover, and always under the last reply. They never move the text.
- [x] **Selecting text (5)** with the mouse, across paragraphs, code and tables of one message. Copy with ⌘C.
- [x] **Right-click (5)** on text: copy, copy as Markdown, quote in reply, select all. On a link: open, copy address. On code: copy code.
- [x] **Quote in reply** puts the text into the message box as a Markdown quote.

## 3. Changing a conversation

- [x] **Edit and send again (7).** The new message takes the old one's place, and a new reply is made.
- [x] **Regenerate (6)** keeps the reply before it. `‹ 2/3 ›` switches between versions, of replies and of edited messages.
- [x] **Fork (6)** copies everything up to a message into a new thread.
- [x] **Like and dislike (6)** are kept in the thread. They are sent to nobody.
- [x] **Numbers (6):** time to the first word, total time, words per second, tokens in and out. Cost, at the [price](#7-prices-and-reports) of that moment.

**How versions are kept.** `Thread.messages` stays the conversation you see, and the only thing a provider gets. What an edit or a new reply replaces moves to `Thread.branches`: the message it followed, and everything after that. Switching swaps the two. So each version is a path of its own: after regenerating the third-last reply, the last two are gone from view, and going back to the first version brings them back. There is no undo for the conversation, only this choice. So nothing is lost, and the rest of the code goes on working with one list. This keeps [history only grows](../decisions/0011-history-only-grows.md) true within each branch.

The types, commands and events are in `packages/protocol` (version 4), and the store keeps the new fields. The server and the app don't use them yet.

**Files are not versions.** If a reply changed files, editing or regenerating doesn't change them back. The app says so. The Undo button on a tool's change to a file is separate from versions, and changes only that file.

## 4. The queue

- [x] **Messages can wait in a queue (9)** while a reply is being written. It is shown above the message box.
- [x] **For each message in it:** send now, edit in place, copy, delete, and move by dragging or with the keyboard.
- [x] **Send now** stops the current reply, keeps what it has written, and sends. Enter does the same with what is in the message box.
- [x] **The hint under the message box goes.** Pointing at Send shows the keys instead, and what each does at that moment.

| Key | No reply is being written | A reply is being written |
|---|---|---|
| Enter | Send | Stop the reply, keep what it has written, and send. A setting changes this to queue |
| ⌘Enter | Send | Add to the queue |
| Shift+Enter | New line | New line |

On Linux it is Ctrl instead of ⌘. Decided by the user on 2026-12-25.

**The server keeps the queue**, so it goes on when the window is closed. After a reply ends well, the next message is sent. After a failure, a Stop or a pause it waits, because the next message may no longer make sense. A question about a tool also makes it wait. What is queued while a reply is written goes on after that reply, also when the queue was paused before. A queue that can't go on says why at its first message.

## 5. Thinking and how much is shown

- [x] **Thinking (10)** has one line that stays: "Thinking…" with the time while it runs, "Thought for 12 s" afterwards. It opens to show the text, also while it is being written. It never appears and disappears.
- [x] **View (10)**, for everything in Settings and for one thread from its header:

| View | Thinking | Tool calls |
|---|---|---|
| Normal | One closed line | One closed line each |
| Focus | Hidden, apart from a sign that it is working | One line for all of them together |
| Thinking | Open | One closed line each |
| Verbose | Open | Open, with output and changes |

Questions that need your answer, errors and changed files are always shown, in every view.

## 6. Appearance

- [x] **Theme (11):** dark, light, or the same as the system. Blood doesn't tell us the system's setting, so find a proper way for macOS and for Linux first.
- [x] **Fonts (11):** one for text and one for code, from those on the computer.
- [x] **Sizes (11):** one for everything, and separately for your messages, replies, headings, code and the sidebar.
- [x] A preview beside the settings, and a button that goes back to the defaults.

## 7. Prices and reports

- [x] **Prices are filled in when models are synced**, from the public list of [models.dev](https://models.dev) (open source, MIT). It is downloaded as a whole, so nothing about you is sent. The address can be changed, or the lookup turned off. Checked on 2026-12-25: it has 330 providers, among them OpenAI, Anthropic, Google and models hosted on Azure and Google Cloud, with cached tokens and higher prices for long input.
- [x] **Your own price** for a model counts before the list's.
- [x] **Local models such as Ollama's cost 0.** A model that costs money but has no known price also adds 0, and the report says how many requests that concerns, so that a total never looks complete when it isn't.
- [x] **Every request is recorded** at the price of that moment: time, account, model, project, tokens, duration, and whether it failed. In files of its own, one for each month, so it stays when a thread is deleted. Never any text of the conversation.
- [x] **Reports**, a page of its own above Settings in the sidebar: a range of dates (today, 7 days, 30 days, this month, your own), filters for account, model and project, totals, a chart by day, and tables by model, account and project. Cost, tokens, requests, failures, and speed.
- [x] The records can be exported as CSV, and deleted. Both cover the whole range of dates, whatever the filters show.

Costs are estimates. The provider's bill is what counts, and it may include discounts, taxes or tools that we don't know about.

## Who builds what

Everything here is in `packages/app`, where two builders already work on tool cards and projects. To avoid building on code that is changing:

1. **Now:** both finish. The project builder then does part 1, because that is their code.
2. **Then the shared types**, by the lead: branches, queue, numbers, ratings, default model, view and appearance settings.
3. **Then at the same time:** messages and selection (2, 5), the server's side of 3 and 4, and appearance (6). The screens for 3 and 4 follow.
