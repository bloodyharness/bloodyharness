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

## Not in this version

Projects, file tools and commands, remote servers, showing the model's reasoning, and following the system's dark or light setting.

## Reporting a problem

Say what you did, what you expected and what happened, with the first line of `build/latest/VERSION`. A screenshot helps.
