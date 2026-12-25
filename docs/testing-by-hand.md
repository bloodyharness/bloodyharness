# Testing by hand

Start the latest tested version by double-clicking `build/latest/start.command`, or run it in a terminal. `build/latest/stop.command` stops its server and the mock OpenAI server. `build/latest/VERSION` says which version it is.

Two accounts are ready: **Mock**, and **Mock without credit**. Their models are [described here](reference/mock-openai.md#models).

These are the things automated tests can't judge, or that nobody has tried in a real window yet.

## The window

- [ ] Typing, selecting, copying, pasting and undo in the message box feel normal.
- [ ] Accents and Nepali input work, and the input popup is in the right place.
- [ ] Scrolling is smooth, also in a long reply (`mock-long`) and while one arrives (`mock-slow`).
- [ ] The window looks right when small, large and full screen.
- [ ] Everything can be reached with the keyboard.

## Chatting

- [ ] `mock-markdown`: headings, lists, tables and code look right. The Copy button on code works.
- [ ] Clicking a link opens the browser.
- [ ] `mock-unicode`: all scripts and emoji show.
- [ ] Send in one thread, switch to another and send there too. Both go on.
- [ ] Close the window during a `mock-slow` reply and open it again. The reply has gone on.
- [ ] Stop and Retry do what you expect.
- [ ] `mock-drop`, `mock-500` and the account without credit: the message says clearly what went wrong.

- [ ] Your threads from the version before still open and look the same.
- [ ] `mock-cutoff` and `mock-refusal`: a short note under the reply says why it ended.
- [ ] The account without credit says that waiting won't help. The other limits say when to try again.
- [ ] Open two windows on the same thread. A message or a retry in one shows correctly in the other.

## Settings

- [ ] Add, edit, duplicate, turn off and delete an account.
- [ ] Changing the address warns that the key will be removed.
- [ ] Models: search, favourite, hide, add by name, set a system prompt.
- [ ] Break a file in `.bloodyharness/data/` on purpose. The rest still works, and Settings names the file.

## New: the window and the sidebar

- [ ] The close, minimise and maximise buttons cover nothing. The strip beside them moves the window, and a double-click on it zooms. No test could check these two.
- [ ] ⌘B and the button collapse the sidebar. It stays that way after a restart.
- [ ] ⌘N, ⌘O and ⌘, work, and pointing at the buttons shows them.
- [ ] ⋯ or a right-click on a thread opens a menu, and nothing moves. Near the bottom it opens upwards.
- [ ] A new thread has the model of the open one. Settings > General has a default for the first.

## New: messages

- [ ] Your messages are on the right. Copy is below a message and shows when you point at it.
- [ ] `mock-thinking`: one line shows that it is thinking. It opens while the text arrives, and stays.
- [ ] The four views in Settings > General.

## New: projects and tools

Use a copy of a project. The permissions haven't had their independent review yet.

- [ ] Open a folder, and start a thread in it.
- [ ] `mock-tool`, `mock-tool-several` and `mock-tool-steps`: the cards say what was done. The [mock server's page](reference/mock-openai.md#models) says what each model does.
- [ ] A question shows the whole command or change. Allow, allow in this thread, and refuse with a note.
- [ ] The modes: ask, allow edits, never ask. Try them for a thread, a project and in Settings.
- [ ] Undo an edit. Change the file yourself first, and it must refuse.
- [ ] Stop during a command.
- [ ] `mock-tool-forever` pauses and can go on. `mock-tool-hostile` gets nothing without your answer.

## Not in this version

Editing and regenerating messages, versions, the queue, selecting text, right-click menus in the chat, prices, reports, appearance, and remote servers. Some of it can be seen with pretend data: `build/latest/bloodyharness --demo`.

## Reporting a problem

Say what you did, what you expected and what happened, with the first line of `build/latest/VERSION`. A screenshot helps.
