# Small features

Status: proposed, 2026-12-25. The user said after testing by hand that the app needs many small features to feel complete. Group 1 is what they asked for. The other groups are our proposals, in the order we recommend.

Not repeated here: what is already in [app feedback](app-feedback.md), [remote servers](phase-2.md) and [later](later.md).

## 1. From the user's test

- [x] The app's name in the header of the sidebar.
- [ ] The button that hides the sidebar reacts to the pointer exactly like "Open a folder". Checked in the real window, since a simulated pointer doesn't prove it. Built, and waiting for the user to try it.
- [x] "Never asks" looks like every other permission mode, without red.
- [x] The thread's menu opens from a sign at the end of its title in the header, shown on hover.
- [x] `⋯` shows on hover for every thread and project in the sidebar. Clicking it doesn't open the thread, and nothing moves.

## 2. Finding things

- [x] **Filter the thread list** by title while typing.
- [x] **Search in all threads**, as planned under [later](later.md#search-over-threads).
- [x] **Find in this thread** with ⌘F: count, next, previous.
- [x] **Command palette** with ⌘K: threads, projects, models and every action, with its shortcut.
- [x] **List of shortcuts** with ⌘/. On keyboards where `/` needs Shift, it opens from the palette.

Every action and its shortcut is in one table, `packages/app/actions.blood`. The palette, the list, the tips and the key bindings read it. New ones go only there.

## 3. Keeping the list tidy

- [x] **Pin** threads to the top.
- [x] **Archive** threads instead of deleting them, and show the archive.
- [x] **Group by time:** today, yesterday, last 7 days, older.
- [x] **Select several** threads to archive, bring back or delete, with ⌘ and ⇧ and a click, or by keyboard.
- [x] **Titles written by a model**, off by default because it costs a request. You choose the model.
- [x] **Previous and next thread** by keyboard.

## 4. Writing

- [x] **Drafts stay** for each thread, also after quitting.
- [x] **↑ in an empty message box** edits your last message.
- [x] **Saved prompts**, inserted by typing `/`. They are kept in **Settings > General > Saved prompts**, for everything or for one project. `{{topic}}` in a text is a place to fill in.
- [ ] **Name a file** of the project by typing `@`, with a list to choose from.
- [ ] **Attach files and images** by dropping or pasting, as [designed](attachments.md). Dropping needs something that Blood doesn't have yet.
- [x] **Your own instructions** for everything, for a project and for a thread.

## 5. While it works

- [ ] **A notification** when a reply ends or a question waits, and the app isn't in front. Clicking it opens the thread. Each kind can be turned off. Built, but never seen: macOS refused it for a test app, perhaps because of its ad hoc signature. It can work only in the real app, not from `start.command`.
- [x] **The number of waiting questions** on the Dock icon.
- [x] **How full the context is**, before the model refuses a message.
- [x] **What the running tool does**, in one line after "Working…" or "Thinking…" below the reply. Tools that begin together are named one after another, 0.7 s each, and the last one still running stays. A quick one stays named until its 0.7 s are over, and after many quick ones the line can be up to about 2.8 s late. It is worked out from when each call began (`packages/app/activity.blood`), so the ordinary tick is enough to move it on.
- [x] **A dot before a thread's title** in the sidebar tells its state, also while the row's button takes the place of the word at its end. Its pulse is read from the clock at each tick, so it asks for no frames of its own. It doesn't follow the system's setting for reduced motion, because `ui` doesn't tell us that.

## 6. Taking things out

- [x] **Export a thread** as Markdown or JSON.
- [x] **Show a file in Finder**, or open it in your editor, from a tool card.
- [ ] **All changes of a thread** in one list.

## 7. The app itself

- [x] **A real macOS app** with an icon, started from Finder instead of a script. `scripts/build-app.sh` makes `build/BloodyHarness.app`. Signing comes later.
- [x] **Size, place and open thread** are remembered.
- [x] **First start:** a short path from nothing to the first reply.
- [x] **About:** version, folder of the data, and a button to copy details for a problem report.

## What Blood offers

Its desktop package has notifications, clicks on them, the Dock badge, showing a file, and dialogs for opening and saving. The Dock badge and showing a file work in a real window. Notifications were refused by macOS. Linux has neither notifications nor a badge in Blood.
