# The app after the first test by hand

Status: planned. From the user's test on 2026-12-25. It is built beside [projects and tools](phase-3.md), in the order below.

Numbers in brackets are the user's points.

## 1. Window and sidebar

- [ ] **Window buttons (1).** On macOS the close, minimise and maximise buttons lie over our content, and Blood expects the app to leave room. Leave a strip at the top of the sidebar, and of the main area while the sidebar is collapsed. The strip moves the window. Not needed in full screen or on Linux.
- [ ] **Collapsing the sidebar (2).** A button in the top strip, and ⌘B, or Ctrl+B on Linux. The app remembers it.
- [ ] **Shortcuts are shown on hover (2)**, on every button that has one, written the way the system does. The usual ones: ⌘N new thread, ⌘, settings.
- [ ] **Order at the bottom (3).** The connection status first, then later buttons, then Settings at the very bottom.
- [ ] **Thread options (4)** open as a dropdown over the list, so that nothing moves. The same for projects, and for a right-click.
- [ ] **New threads keep the model (8).** The first that exists counts: the open thread's model, the model of the newest thread, the default in Settings, the first model in the list.

## 2. Messages

- [ ] **Your messages are on the right (7)**, in a bubble with room to its left. Replies use the full width.
- [ ] **Buttons below a message (6)**, not above: copy, regenerate, versions, like, dislike, fork, numbers. For your own messages: copy and edit. They show on hover, and always under the last reply. They never move the text.
- [ ] **Selecting text (5)** with the mouse, across paragraphs, code and tables of one message. Copy with ⌘C.
- [ ] **Right-click (5)** on text: copy, copy as Markdown, quote in reply, select all. On a link: open, copy address. On code: copy code.
- [ ] **Quote in reply** puts the text into the message box as a Markdown quote.

## 3. Changing a conversation

- [ ] **Edit and send again (7).** The new message takes the old one's place, and a new reply is made.
- [ ] **Regenerate (6)** keeps the reply before it. `‹ 2/3 ›` switches between versions, of replies and of edited messages.
- [ ] **Fork (6)** copies everything up to a message into a new thread.
- [ ] **Like and dislike (6)** are kept in the thread. They are sent to nobody.
- [ ] **Numbers (6):** time to the first word, total time, words per second, tokens in and out. Cost only for models where you entered a price, since the providers' APIs don't tell us.

**How versions are kept.** `Thread.messages` stays the conversation you see, and the only thing a provider gets. What an edit or a new reply replaces moves to `Thread.branches`: the message it followed, and everything after that. Switching swaps the two. So nothing is lost, and the rest of the code goes on working with one list. This keeps [history only grows](../decisions/0011-history-only-grows.md) true within each branch.

The types, commands and events are in `packages/protocol` (version 4), and the store keeps the new fields. The server and the app don't use them yet.

**Files are not versions.** If a reply changed files, editing or regenerating doesn't change them back. The app says so, and offers undo for each edit.

## 4. The queue

- [ ] **Sending while a reply is being written adds to a queue (9).** It is shown above the message box.
- [ ] **For each message in it:** send now, edit in place, copy, delete, and move by dragging or with the keyboard.
- [ ] **Send now** stops the current reply, keeps what it has written, and sends. ⌘Enter does this from the message box.
- [ ] **The hint under the message box goes.** Pointing at Send shows Enter, Shift+Enter and ⌘Enter instead, and what each does at that moment.

**The server keeps the queue**, so it goes on when the window is closed. After a reply ends well, the next message is sent. After a failure, a Stop or a pause it waits, because the next message may no longer make sense. A question about a tool also makes it wait.

## 5. Thinking and how much is shown

- [ ] **Thinking (10)** has one line that stays: "Thinking…" with the time while it runs, "Thought for 12 s" afterwards. It opens to show the text, also while it is being written. It never appears and disappears.
- [ ] **View (10)**, for everything in Settings and for one thread from its header:

| View | Thinking | Tool calls |
|---|---|---|
| Normal | One closed line | One closed line each |
| Focus | Hidden, apart from a sign that it is working | One line for all of them together |
| Thinking | Open | One closed line each |
| Verbose | Open | Open, with output and changes |

Questions that need your answer, errors and changed files are always shown, in every view.

## 6. Appearance

- [ ] **Theme (11):** dark, light, or the same as the system. Blood doesn't tell us the system's setting, so find a proper way for macOS and for Linux first.
- [ ] **Fonts (11):** one for text and one for code, from those on the computer.
- [ ] **Sizes (11):** one for everything, and separately for your messages, replies, headings, code and the sidebar.
- [ ] A preview beside the settings, and a button that goes back to the defaults.

## Who builds what

Everything here is in `packages/app`, where two builders already work on tool cards and projects. To avoid building on code that is changing:

1. **Now:** both finish. The project builder then does part 1, because that is their code.
2. **Then the shared types**, by the lead: branches, queue, numbers, ratings, default model, view and appearance settings.
3. **Then at the same time:** messages and selection (2, 5), the server's side of 3 and 4, and appearance (6). The screens for 3 and 4 follow.
