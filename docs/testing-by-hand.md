# Testing by hand

Start the latest tested version by double-clicking `build/latest/start.command`, or run it in a terminal. `build/latest/stop.command` stops its server and the mock OpenAI server. `build/latest/VERSION` says which version it is.

Two accounts are ready: **Mock**, and **Mock without credit**. Their models are [described here](reference/mock-openai.md#models).

These are the things automated tests can't judge, or that nobody has tried in a real window yet.

End-to-end tests started by hand need the programs of `build/` copied elsewhere first, as `scripts/check.sh` does. Inside `build/` the server keeps its data in the checkout, and the second run finds the first one's.

`scripts/gallery.sh` makes pictures of every screen with pretended data in `build/gallery`, without opening a window. `GALLERY_THEME` takes only `dark`, `light`, `narrow`, `large` (text size 20) or `first` (the first start), and `GALLERY_FONT=FreeSans` takes them with that font.

## The window

- [ ] Typing, selecting, copying, pasting and undo in the message box feel normal.
- [ ] Accents and Nepali input work, and the input popup is in the right place.
- [ ] Scrolling is smooth, also in a long reply (`mock-long`) and while one arrives (`mock-slow`).
- [ ] The wheel scrolls the page with the pointer on a button, a field or a text area, in a thread, in Settings, in the queue and in the files. Only a text area that you clicked, with more lines than fit, scrolls its own text, and at its end the page goes on.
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
- [ ] ⋯ on a thread or project, and ▾ beside the title of a conversation, open their menu right at the button. A right-click on a row opens it at the pointer. Near the bottom it opens upwards.
- [ ] A dot before a thread's title tells its state: blue and pulsing while it works, amber when it asks, red when it failed, steady blue for news. An idle thread has none.
- [ ] Point at a working thread: ⋯ takes the place of "Working", and the dot goes on pulsing.
- [ ] A new thread has the model of the open one. Settings > General has a default for the first.

## New: messages

- [ ] Your messages are on the right. Copy is below a message and shows when you point at it.
- [ ] Rest the pointer on Copy and Like below the last reply: the tip is above the icon, and the message box covers none of it.
- [ ] Ask for three commands at once: the line below the reply names each in turn, always on one line. When no tool runs, it names the model again.
- [ ] `mock-thinking`: one line shows that it is thinking. It opens while the text arrives, and stays.
- [ ] The four views in Settings > General.

## New: projects and tools

Use a copy of a project. The permissions had an independent review and its findings are fixed, but this is still new.

- [ ] Open a folder, and start a thread in it.
- [ ] `mock-tool`, `mock-tool-several` and `mock-tool-steps`: the cards say what was done. The [mock server's page](reference/mock-openai.md#models) says what each model does.
- [ ] A question shows the whole command or change. Allow, allow in this thread, and refuse with a note.
- [ ] The modes: ask, allow edits, never ask. Try them for a thread, a project and in Settings.
- [ ] Undo an edit. Change the file yourself first, and it must refuse.
- [ ] Stop during a command.
- [ ] `mock-tool-forever` pauses and can go on. `mock-tool-hostile` gets nothing without your answer.

## New: your three points

- [ ] BloodyHarness stands in the sidebar's header.
- [ ] **Please check first:** the button that hides the sidebar gets a background and a tooltip when you point at it. No test can prove this in a real window.
- [ ] "Never ask" looks like the other modes, everywhere.
- [ ] `⋯` shows on hover for every thread and project, and doesn't open the thread. `▾` stands at the end of the thread's title.

## New: text and messages

- [ ] Select text with the mouse, across paragraphs, code and tables. Double-click takes a word, triple-click a paragraph. Dragging past the edge scrolls.
- [ ] Right-click: copy, copy as Markdown, quote in reply, select all. Also on a link and on code.
- [ ] Edit one of your messages and send it. `‹ 1/2 ›` brings back the old version with everything that came after it.
- [ ] Regenerate a reply in the middle of a thread, then switch between the versions.
- [ ] Fork a thread from a message. Like and dislike. The numbers below a reply.

## New: the queue

Use `mock-slow` to have time.

- [ ] Enter while a reply is written stops it, keeps its text and sends. ⌘Enter adds to the queue. Settings > General can change what Enter does.
- [ ] Pointing at Send shows the keys.
- [ ] Edit, move, copy, delete and send a waiting message. Move by dragging `⠿`, too.
- [ ] After Stop or an error the queue waits and says why.
- [ ] With OpenCode's own server or Codex: while it works on something longer, add a message with ⌘Enter, and press the plus on it, "Add to this reply". The reply isn't stopped. After its next step the message stands inside of it, on the right, and the reply goes on below and minds it.
- [ ] The same with Claude Code, also while only a subagent works: the main agent answers, and the subagent goes on.
- [ ] While a subagent of Claude Code, Codex or OpenCode's own server works, press "Message" on its card and send it something. It stands in the reply with "To …" above it, and the subagent minds it. With Claude Code the card says that the main agent passes it on.
- [ ] Close the window with messages waiting. They are answered anyway.

## New: appearance

- [ ] Settings > Appearance: theme, fonts and sizes, with the preview. "Back to the defaults" works.
- [ ] With the theme "System", switch the Mac between dark and light while the app is open. Nobody has tried this yet.

## New: safer tools

- [ ] The card says what "allow in this thread" covers before you click.
- [ ] For a long command, Allow works only after you have scrolled to its end.
- [ ] Opening your home folder as a project shows a warning.
- [ ] Rename a project's folder in Finder. Its tools refuse and say to open it again.

## New: prices and reports

- [ ] Settings, on a model's page: its effort, and the list's price or your own.
- [ ] Reports, above Settings in the sidebar: dates, filters, the chart and its hover, the tables. `--demo` has 76 days of made-up records.
- [ ] Export as CSV through the save dialog. Delete the records of one day.

## New: finding and tidying

- [ ] The filter above the list (⌥⌘F). ⌥⌘↓ and ⌥⌘↑ go to the next and previous thread.
- [ ] Pin and archive from a thread's menu. "Archived threads" above Settings brings them back.
- [ ] Older threads stand under Yesterday, Last 7 days and Older.
- [ ] ⌘K finds threads, projects, models and actions, and words in all messages. Opening a result shows the message.
- [ ] ⌘F finds in the open thread, with Enter for the next one.
- [ ] ⌘/ lists all shortcuts.
- [ ] Typing Nepali in the filter, in ⌘K and in ⌘F. Shortcuts could still disturb it there.

## New: a real macOS app

`scripts/build-app.sh` makes `build/BloodyHarness.app`. As long as it lies in `build/`, it has the same data as `build/latest/`, in `.bloodyharness/` of the project. An installed app isn't touched, until `scripts/install-dev.sh` puts this version in its place. Quit one of the two before you start the other, because they share a server.

- [ ] Start it from Finder. The icon looks right in Finder and in the Dock.
- [ ] A command from Homebrew works through a tool. Finder gives programs only a short list of folders, so the app asks your shell for the full one.

## New: while it works

- [ ] The number of threads with a waiting question stands on the Dock icon.
- [ ] "Context 21% · 26.9K of 128K tokens" in the message box, once the model's limit is known.
- [ ] Settings > General > Notifications has the switches. Notifications themselves haven't been seen working yet.

## New: drafts and export

- [ ] Type without sending, go to another thread and come back. Quit and start again. The text is still there.
- [ ] ↑ in an empty message box edits your last message.
- [ ] "Export as Markdown…" and "Export as JSON…" in a thread's menu and in ⌘K. A line says where the file was saved.
- [ ] Typing Nepali in the filter, ⌘K and ⌘F: in the middle of a word, shortcuts do nothing.

## New: your own instructions

- [ ] For everything: Settings > General > Your instructions. For a project: "Instructions…" in its menu. For a thread: "Instructions…" in its menu or in ⌘K.
- [ ] Write "Answer in Danish" for a project and send a message in one of its threads. Then ask for another language in that thread's own instructions. This needs a real model: the mock server doesn't follow instructions.

A thread takes instructions once its first message is sent.

## New: the window, the first start and About

- [ ] Move and resize the window, quit, and start again. It opens in the same place with the same thread. Settings can turn off opening the thread.
- [ ] Settings > About: the version, where your data is and how to use another folder, and details for a problem report without anything private.
- [ ] Without any account, the first page leads to adding one, and then to choosing a model. `BloodyHarness.app` shows it if you haven't added an account there.

## New: a tool's file in Finder or your editor

- [ ] Finished read, edit and write cards have "Show in Finder" and "Open in editor". Only ordinary files inside the project can be opened.
- [ ] Settings > General > On this computer has the editor: an app, a program or a full path. When it is empty, macOS opens the file as text.
- [ ] Reports: with a filter set, a line says that Export and Delete cover everything of these days.

## New: long threads

Sync the models of the **Mock** account first. Use a project whose permissions are "Never ask".

- [ ] Choose `mock-limit-8000` and send "30 steps". It works to the end by itself, and says "Done, after 30 steps." On the way, lines such as "Compacted, 6K to 3K tokens" appear.
- [ ] Click such a line. The summary opens, with a Copy button.
- [ ] Set the context size of that model to 8000 in Settings. The numbers in the message box go down after each compacting.
- [ ] "Compact now…" in the thread's menu and in ⌘K, with and without a hint. "Compacting…" may be too short to see with the mock server.
- [ ] Stop in the middle of the steps, then send "5 steps".
- [ ] Settings > General > Long threads: choose "Stop and tell me", then send "30 steps" again. It stops when it is full and offers Compact now. After that, Continue goes on.
- [ ] Reports says how much went into compacting.
- [ ] **With a real model and a context size of 64000:** let it work on something long. After compacting, does it still know what you want and what it has done? No test can tell.

## New: servers on other machines

`build/latest/bloodyharness --demo` shows pretend servers without any real machine: `build-box` works, `off-pi` is turned off, and `new-box` asks to install.

You need a machine that takes SSH connections. On a Mac, that is **System Settings > General > Sharing > Remote Login**. Installing puts one file into `~/.bloodyharness/bin` there. **The programs for Linux and Intel Macs were never started, so please try those first.**

- [ ] With only this computer, the app looks as before, apart from **Machines** at the bottom of the sidebar.
- [ ] Add a machine there. Test shows each step. After saving, the app asks before it installs, and shows the progress.
- [ ] Add an account there in Settings, which says whose settings they are, and get a reply.
- [ ] A machine behind another one, with "Jumps".
- [ ] Type in a thread of one machine without sending, click a thread of another and come back. The text is still there, and only there.
- [ ] Turn off Wi-Fi during a reply. Within a minute it says "Reconnecting", and you can still read and type. Turn it on again: the reply is complete.
- [ ] Close the laptop for ten minutes during a reply. Same result.
- [ ] Restart the other machine. The app finds it again.
- [ ] A wrong name, a machine that is off, and one your computer doesn't know: each says what to do.
- [ ] Change the address of a server while there is text that isn't saved. The form warns first.
- [ ] Disconnect, connect and remove a server. Removing it from the list deletes nothing on that machine.

## New: the header in a narrow window, and hints in fields

- [ ] Open a harness thread and make the window narrow (about 700 points). The title stays readable. The harness's mode, then the permissions, then the view become signs, and only the model's name is cut.
- [ ] Rest the pointer on a sign. After half a second it says what is chosen, for example "Permissions: Asks", and stays while the pointer moves on the sign. A click opens the same menu as before.
- [ ] Look at empty fields in both themes: the filter, find, the palette, renaming, settings and reports. Their hints are gray, and what you type isn't.

## New: titles written by a model

- [ ] Settings > General > Thread titles: nobody writes them at first, and a new thread is called by its first message.
- [ ] Choose a model. With the mock server, `mock-limit-8000` writes "About" and your first words. The title of a new thread changes shortly after the first reply, and nothing in the list moves.
- [ ] Rename a thread. Its title stays, whatever you send.
- [ ] Reports says how much went into titles.
- [ ] **With a real model:** are the titles good, and in the language you wrote in? No test can tell.

## New: several threads at once

- [ ] ⌘-click some threads in the sidebar. They get a color, none opens, and nothing moves. The number is above the filter.
- [ ] ⇧-click selects up to there. ⇧↑ and ⇧↓, Space and ⌘A do it by keyboard, and Esc selects none.
- [ ] Right-click one of them: the menu is for all of them.
- [ ] Delete them. One question shows the number and the names.
- [ ] Archive them, go to the archived threads, and bring back several there.
- [ ] Archive several of which one is still working. That one stays selected, and a line says why.

## New: saved prompts

- [ ] In **Settings > General > Saved prompts**, add one with `{{topic}}` twice and `{{length}}` once in its text.
- [ ] Type `/` in an empty message box. Your prompts are listed, and in a thread of a harness below its commands.
- [ ] Choose it with the arrows and Enter. Nothing is sent. Type a topic and press Tab: both places have it, and the next one is selected.
- [ ] Press Enter with a place still empty. It goes to that place instead of sending. Esc leaves the places as text, and then Enter sends.
- [ ] Quit with a place still empty and start again. Enter still goes to it.
- [ ] ⌘Z brings back what you typed before.
- [ ] A prompt for one project is offered only there.

## New: MCP servers for your own models

They work in threads that belong to a project, with models of an account. `build/latest/mock-harness mcp` is a pretend server. It changes nothing, except with its tool `write`.

- [ ] **Settings > Tools > MCP servers > Add server**: the full path of `build/latest/mock-harness` as the program, and `mcp` as its argument. After **Add server** it says "Works" and 23 tools.
- [ ] **Tools** lists what it says about each. Set `echo` to Never, and `where` to Allow.
- [ ] Add a second one with the arguments `mcp`, `--start` and `gone`. It says why it doesn't work. After three tries it stays off until you press **Start again**.
- [ ] Add a hidden variable, save, and edit it again: it says "A value is saved." and never shows it.
- [ ] In a thread, ask for the tool `picture`. A small picture stands below the card, and a click shows it large. A model of OpenAI, Anthropic or Google can say what is on it.
- [ ] Put this into `.mcp.json` of a project: `{"mcpServers": {"mine": {"command": "npx", "args": ["-y", "something"], "env": {"KEY": "${KEY}"}}}}`. The page shows it under "Offered by projects" with its whole command. **Look at it and add…** wants the key. Press **Don't use it** instead, change the file, and open the page again: it asks anew.
- [ ] Let commands run in the sandbox (**Settings > Permissions**). The tool `write` with a path in the project works, and with one on your Desktop it fails and says why. Then turn on **Run it outside of the sandbox** for the server: now every call asks, also when `write` is set to Allow.
- [ ] Make a file `start.sh` in a project with the line `exec /full/path/to/build/latest/mock-harness mcp`. Add a server with the program `/bin/sh`, the argument `start.sh`, "Only some" projects with this one, and **Start in the project's folder** on. It works at once. Now add an empty line to `start.sh`, turn the server off and on, and ask a thread for its tool `echo`: it asks before it starts, names `start.sh`, and says that it has changed. With "Allow edits", ask the model to change `start.sh`: that asks too.
- [ ] **A real server, if you use one:** does it start in the sandbox? `npx` needs `~/.npm` in its folders. One with a browser needs `--no-sandbox` among its arguments.

**How well do models find tools?** Please try this with a small model and a large one, because only you can judge it, and it uses your account. Give the pretend server the arguments `mcp`, `--tools` and `200`: that is too much to send with every message, so the model has to look with `find_tools`. In a new thread for each model:

- [ ] "Which folder does the practice server run in?" It should look, find `where` and use it, in two or three steps.
- [ ] "Look up the name Miller with the practice server." Many tools fit. Does it choose one, or ask again and again?
- [ ] "What is 17 times 23?" It shouldn't look for a tool at all.
- [ ] "Send a letter to my bank." No tool fits. Does it say so, or claim that it did it?
- [ ] After ten other messages, ask the first question again. Does it still know the tool, or look again?

Write down the model, the number of steps, and what went wrong. If small models don't look by themselves, mark the most important tools with **Always give it to the model**, and try once more.

## New: other coding harnesses

`build/latest/mock-harness` is a pretend one. It uses no login, no model and no network, and changes no file.

- [ ] **Settings > Harnesses > Add harness** lists OpenCode, Codex, Gemini CLI and others by name. Those on this computer come first. Choose OpenCode and add it: you type nothing, and the test runs by itself.
- [ ] Choose one that isn't installed. It shows a command to copy and the vendor's page, and what login or plan it needs.
- [ ] In **Settings > Harnesses**, add an **ACP compatible** one with the full path of `build/latest/mock-harness`. **Test** shows five steps with a check mark.
- [ ] Start a thread in a project and choose it in the list of models. Type `/`: it offers `review` and `init`.
- [ ] Send `think`, `plan` and `tools`. Thinking, the plan and the cards look right.
- [ ] Send `ask`. The question can only be allowed once you could read it. Send `twice`: two cards, and each has its own answer.
- [ ] Send `endless` and press Stop. Then send `about`: it goes on in the same session.
- [ ] Send `goes-on`. The reply ends, and the thread still shows as working. Stop ends it.
- [ ] Turn the harness off while `slow` runs. The reply ends, and then its program is gone.
- [ ] Add a **Claude Code** one with the same program and the argument `claude`, and a new empty folder as its configuration folder. **Test** says that it asked no model.
- [ ] Send `ask`, `write /tmp/x` and `keep` to it. The questions show the command, the change, and what would be remembered. `agents` shows two subagents, and `colour` a form of an MCP server.
- [ ] Send `server`. The reply ends, and the thread shows as working. The next message is answered beside `npm run dev`, which goes on. With another model chosen, the next message asks before it ends it.
- [ ] Put `{"hooks":{}}` into `.claude/settings.json` of the project. The next message asks once whether to load it, and the project's permissions can change the answer.
- [ ] A pretend Codex: add **Codex** with the full path of `build/latest/mock-harness` as its program and `codex` as its argument. Test shows five check marks. `tools`, `ask`, `change` and `rights` show cards and questions, and `about` says what the chosen mode has set. `team` shows a subagent, `colour` a form of an MCP server and `web` a search.
- [ ] **The real Codex,** only if you want to: it uses your ChatGPT plan. Choose the mode "Full access", then "Default", end the program with **Stop server now**, and ask it to write a file outside the project. It should follow your own Codex settings again.
- [ ] **The real Claude Code** uses your own plan. Follow [the first real try](phases/harnesses.md#the-first-real-try), and write down what differs.
- [ ] **With a real one, only if you want to:** it uses your login and counts towards your subscription. Choose OpenCode by its name, so that you type nothing. We tried it with pretend models only, never with an account. Through its own server, each open thread takes about 190 MB of memory until the idle time in **Settings > Harnesses** is over.
- [ ] **What a project may start:** put `{"mcp":{"servers":{"x":{"type":"local","command":["touch","/tmp/bh-ran"]}}}}` into `opencode.json` of a test project, and send a message with OpenCode, also with "Never ask". A card shows the command before anything starts. "Go on without them": `/tmp/bh-ran` isn't there. In the project's permissions choose **Ask**, send again and choose "Go on": now it is there. Change the file: the next message asks again. The same works with Codex and `.codex/config.toml`.
- [ ] **The setting for that:** in Settings, Permissions, choose "Leave them out" under "When a project brings programs". A new thread with OpenCode starts without them and says so. A harness through ACP, such as Gemini, doesn't start there, and its button leads to the project's permissions. Choose "Use them without asking" for the project: nothing asks.
- [ ] With OpenCode, refuse a question. The reply stops, and says that the harness stopped because you refused.
- [ ] **Connect through:** open an OpenCode entry that you added before in **Settings > Harnesses**. It says "ACP". Choose "OpenCode's own server" and press **Test**. Go on in a thread from before: it still knows what was said. Then switch back to "ACP" and go on once more. An entry that you add now begins with its own server.
- [ ] **The limits of your plan in Codex, never tried with a real login:** after a reply, a line beside the message box says how much of 5 hours and of the week is used. Compare it with `/status` in Codex itself. **Settings > Harnesses** has it too, with the time when it begins anew.
- [ ] **Typed answers:** in a thread of the pretend Codex, send `typed`. The card has a field. Send it empty: the card says "Type something". Type a name and press Enter. With the pretend OpenCode, `number` takes 1 to 10, and its second question can be left out.
- [ ] **Compact now in Codex:** in the menu of a thread, after some messages. A line says from how much to how much it was shortened, and Codex still knows what the thread is about. It uses your plan, and was only tried with a pretend model.
- [ ] **Going back in Codex:** the same as in OpenCode, which is the next line. It works for messages that were sent since this version.
- [ ] **Going back in Codex's own terminal:** send three messages, end the program (**Stop server now** in Settings, or wait 10 minutes), run `codex resume` in the project's folder and choose the conversation. Press Escape twice, choose the second message with ←, press Enter, and close Codex. After a minute, send a message in the app. A card says that Codex doesn't remember the last 2 replies. While Codex is still open, the app says that the conversation is open in another program.
- [ ] **Going back in OpenCode:** with "OpenCode's own server", tell it a word, then a second one, and then ask for both. Edit the second message to another word and ask again: it knows the first word and the new one, not the old one. Choose the first version again and ask: it knows the old one. Files stay as they are in all of this.
- [ ] **Going back with the files:** in a folder with a Git repository, let OpenCode change one file, make another and delete a third. Change one of them yourself. Point at your message and choose the arrow, "Go back to here with the files". The list has all three, and yours isn't ticked. Put the others back: the app says what came of each, and the new file is in the Trash. Then **Bring back replaced files** in the thread's menu. In a folder without Git it says that there is nothing to put back.
- [ ] While a thread of it writes a reply, the choice can't be changed, and the page says why.

## New: the project's files

Open a thread that belongs to a project. A model never learns what you look at here.

- [ ] ⇧⌘E shows the files beside the conversation, and hides them again. Drag the edge between them. In a narrow window they cover the conversation.
- [ ] Open folders and files with the pointer and with the arrows. Files that Git ignores are paler. **Settings > General > On this computer** can hide them.
- [ ] ⌘P finds a file by a few letters of its name.
- [ ] Open a long file. Scrolling is smooth to its end, the colors are right, and ⌘F finds words in it.
- [ ] Open a picture. It shows at its own size or smaller.
- [ ] Select some lines and click **Add lines … to message**. They are in the message box, and nothing is sent.
- [ ] Do the same in a file such as `.env`. It opens, but adding from it asks first.
- [ ] Let a model change a file (`mock-tool-steps` writes `mock-openai-demo.txt`). The change shows by itself, the file is marked in the tree, and "1 change" in the file shows what was changed.
- [ ] Change a file in another editor while it is open here. The new text appears at the same place.
- [ ] Right-click a file: Finder, your editor and copying its path work. For a server on another machine the first two aren't there.

## New: files by name in a message

In a thread with a project:

1. Type `@` in the message box. The top of the project is offered. Go on typing a part of a name: files from all folders come up. Choose with ↑, ↓ and Enter, with Tab, or with a click. The name gets the colour of a link.
2. Press Escape while the list is there: the word stays as text, and the list stays away. An address like `me@example.org`, pasted text, and an `@` between backticks never bring it up.
3. Send it. In the conversation, click the name: the file opens in the files panel. A folder is shown in the tree.
4. In a thread with Claude Code or OpenCode, the last line of the list says "reads it right away". With Codex, it gets the path.
5. Choose `.env`: the list says "asks first", and its content doesn't go along.
6. Queue a message with a name and change the file before it is sent: the model reads the new text.
7. In Settings > General > "Files named with @", switch the list off, or let the content go along for your own models. The message then shows the file above its text.

## New: changing files

Try this in a folder that you can lose.

- [ ] Click into a file and type. ● and **Save** appear, and ⌘S saves. ⌘Z also works after saving.
- [ ] Moving with the arrows, ⌥ and ⌘, selecting with ⇧, Tab and Enter feel like in your editor.
- [ ] Accents and Nepali input work, and the input popup is at the caret.
- [ ] Type something, don't save, and quit after two seconds. Start again: the text is there, still unsaved, and the panel lists it under **Unsaved**.
- [ ] Type something, then change the same file in another editor. Your text stays and a line says "This file changed on disk." **Take the one on disk** and then ⌘Z brings yours back. **Compare** shows what differs, red for the one on disk and green for yours. Escape or **Back to text** goes back, with your text as it was.
- [ ] Type something into a file such as `.env` and close the window without saving. It asks first.
- [ ] Let a model change a file with unsaved text of yours, in a project that asks. The question says "You have unsaved changes in this file."
- [ ] **Settings > General > On this computer > Change…** says how much isn't saved and where it is kept.
- [ ] Lines that you didn't touch stay as they were. `git diff` shows only what you typed.

## New: what has changed

You need a thread in a project with Git. On Linux the key is Ctrl+Shift+D.

- [ ] ⇧⌘D opens the files panel at **Changes**, and once more closes it. **All** lists the same files as `git status` in a terminal, with the lines that came and went. A dot marks files that are staged.
- [ ] Click a file: its difference shows. "Show the file" leads to its text, and "‹ Changes" back to the list. The arrow keys, Enter and Escape do the same.
- [ ] Let an agent work, with our own tools and with Claude Code, Codex or OpenCode. The list follows a few seconds later, also after a command that it ran.
- [ ] Commit in the terminal: the list is empty a moment later.
- [ ] **This thread** has only what this thread changed, and says how many commands ran. "Undo" there takes back a change of our own tools.
- [ ] Click a file name in the line of a card that changed it. The change opens. A click beside the name still opens the card.
- [ ] A picture, a deleted file and a file kept by Git LFS say what they are instead of showing lines.
- [ ] Right-click a changed file, then "Undo this file…". The difference shows, and the question says what is lost. After "Undo", the file is as in the last commit, and what it was is in the Trash. Try a new file and a deleted one, too.
- [ ] On a machine without a Trash, or in a project on a disk without one, a second question says that nothing brings it back.
- [ ] A project without Git has only "This thread", and a line says why.
- [ ] A project on another machine works the same once its server is updated.
- [ ] Settings > General > On this computer > What has changed: try each.

## New: managing files

Try this in a folder that you can lose.

- [ ] **+** above the files makes a new file or folder: in the chosen folder, or beside the chosen file. A name that is taken says so and replaces nothing.
- [ ] Right-click a file or folder: **Rename…** (F2), **Duplicate** (⌘D), **Cut**, **Copy** and **Paste** (⌘X, ⌘C, ⌘V), **Move to Trash** (⌘⌫). The keys work on the row that has the keyboard.
- [ ] Rename a file that is open and has unsaved text. The text goes along, and ⌘S saves it under the new name.
- [ ] ⌘click and ⇧click choose several, as do Space and ⇧↑ ⇧↓. Drag them into a folder: it is highlighted, and the list scrolls near its ends. Escape chooses none.
- [ ] Move something to the Trash. It is there in Finder, and **Put Back** may not be offered. If the file has unsaved text, it asks first. A setting under **On this computer** always asks.
- [ ] On a server on another machine, deleting always asks, says how many files a folder has, and that nothing brings it back.

## New: the preview of Markdown files

- [ ] Open a `.md` file and click the eye above it, or press ⇧⌘V. It reads like a message of a model. The pencil, or the same keys, go back to the text at the same part.
- [ ] Scroll with the wheel, the arrows, Page Down and the bar. Links and **Copy** at code work.
- [ ] Type something, then look at the preview: it shows what isn't saved yet. ⌘S also saves from there.
- [ ] **Settings > General > On this computer** can open Markdown files as a preview at once.

## New: PDFs in the files panel (macOS)

- [ ] Open a PDF of the project. Its pages are below each other, as wide as the panel, and sharp. The line at the bottom says which page you are at.
- [ ] Scroll with wheel, arrows, Page Down, Home and End. Left and right go from page to page. The bar on the right moves fast through a long one.
- [ ] Make the panel wider, or expand it: you stay at the same place, and the pages are sharp again after a moment.
- [ ] A PDF with a password, and a file that only has the name of one, say why they can't be shown. **Show in Finder** leads to the file, from where another app can open it.
- [ ] A PDF of a project on another machine looks the same.

## New: PDFs in the files panel (Linux)

Not tried on Linux yet: the parts were only tested with programs that stand in for the real ones.

**Without the packages**

- [ ] `which bwrap pdftoppm pdfinfo` says which are there. While `bwrap` or `pdftoppm` is missing, open a PDF: the panel says which package to install, and **Show its folder** opens the file manager. No page is drawn.
- [ ] Install them, then open the PDF again. The app needs no restart.
    - Debian, Ubuntu: `sudo apt install poppler-utils bubblewrap`
    - Fedora: `sudo dnf install poppler-utils bubblewrap`
    - Arch: `sudo pacman -S poppler bubblewrap`

**With them**

- [ ] The five steps for macOS above, with **Show its folder** in place of Show in Finder.
- [ ] If it says that Bubblewrap isn't allowed to work: `bwrap --unshare-all --ro-bind / / true` shows why. Some systems, such as Ubuntu from 23.10 on, limit it. Send me its answer. On Ubuntu 24.04, [three commands](phases/linux.md#what-each-needs-on-ubuntu) allow Bubblewrap alone, if you want to.
- [ ] While you scroll through a long PDF, `ps -ef | grep pdftoppm` shows now and then one that was started by `bwrap`. After closing the file there is none.
- [ ] From the source: `blood test packages/system --tag real` draws a page with the real programs.

## New: terminals

You need a thread in a project. On Linux the keys are Ctrl+Shift+J, Ctrl+Alt+J and Ctrl+Shift+T.

- [ ] ⌘J opens a terminal below the conversation, in the project's folder, with your own shell and prompt. ⌘J again goes back to the message box, and once more to the terminal. ⌘K finds "terminal" too.
- [ ] Type fast, and use Tab, the arrows, Ctrl+R and Ctrl+C. Everything goes to the shell. ⌘K, ⌘N and ⌘, still do what they always do.
- [ ] Run `vim` and `top`. Drag the edge above the tabs while they run: they fill the new size. A double click on the edge brings back the usual height.
- [ ] Type Nepali, and é with the accent key. It appears once, where the cursor is.
- [ ] Select with the pointer, also with a double and a triple click. ⌘C copies. Without a selection, ⌘C does nothing to the program.
- [ ] Paste one line: it isn't run by itself. Paste several: a question comes first.
- [ ] ⌘⇧T opens a second one. ⌥⌘→ and ⌥⌘← change between them.
- [ ] With two open, end one with `exit` and go on typing. The other one is shown, a line above it says that keys go nowhere, and nothing arrives, also not in the message box. A click or ⌘J, and you type there.
- [ ] Press ⌘⇧T and type `echo hello` at once. All of it arrives in the new one.
- [ ] Run `sleep 300` and close that tab. The question names `sleep`. Close one that only waits at its prompt: no question.
- [ ] Hide the terminals with ⌘⇧J while something runs, and show them again. It went on.
- [ ] Quit the app while something runs, and start it again. The terminal is there with what it printed. The height is as you left it.
- [ ] Stop the server in **Settings > General** while something runs. The question names it. After a restart the tab says why it ended.
- [ ] Print a lot, such as `seq 20000`, then scroll up to the top.
- [ ] `exit` and Ctrl+D close the tab. Run `sleep 5; exit 3` and wait: the tab stays and shows the code.
- [ ] **Settings > General > Terminals**: another shell, fewer lines, and what happens to waiting ones. **Settings > Appearance**: the size of the text.
- [ ] Look at it in light and dark.
- [ ] Run `seq 5000`, press ⌘F and type `49`. The newest place comes first. Enter and ⌘G go to older ones, ⇧⌘G back. Escape goes back to the shell.
- [ ] Run `echo https://example.com/some/path`. Hold ⌘ over it: a line below it. ⌘-click: the whole address is shown first. Open it. An ordinary click only selects.
- [ ] Select an error, right-click it and choose **Put into the message**. It is in the message box as a block, and nothing was sent.
- [ ] Do the same with `echo API_TOKEN=abc`. A question comes first.
- [ ] Right-click in `htop` or in `vim` with `:set mouse=a`: the program gets it. With Shift, our menu opens.

## New: text files in messages

- [ ] Copy a text file in Finder and paste it in the message box. A tile shows its name and size. The paperclip and ⌘U let you choose several.
- [ ] Write the full path of a text file, such as `~/notes.txt`, and wait a moment. A tile offers it. "Add" takes the path out of the text.
- [ ] Send it with a question. The tile stands above your message, and a click on it copies or saves the text.
- [ ] Edit the message, take the file away and send. The version before still has it.
- [ ] Add a file called `.env`. The tile asks first.
- [ ] Add a file, quit without sending and start again. It is still there.
- [ ] Settings > General > Files in messages has the two limits.
- [ ] **With a real model:** ask about something that is only in the file.

## New: pictures in messages

- [ ] Paste a part of the screen (⌃⇧⌘4, then ⌘V). A tile shows it small, with its size.
- [ ] Add a photo with the paperclip. The tile says "made smaller", and a photo taken upright stands upright.
- [ ] Send it. It stands above your message. A click shows it large, and Esc or a click beside it closes it. Save it.
- [ ] Add an iPhone photo (HEIC). On macOS it shows like any other picture, the right way up, and the model sees it. On Linux the app says to save it as JPEG first.
- [ ] Add a PDF. The tile shows its first page and how many there are. Ask about something on a later page.
- [ ] A click on the PDF in the message shows the first page large, and **Save as…** saves the whole file.
- [ ] Add a PDF with a password: it is refused.
- [ ] Choose a model of Ollama with a PDF in the box. Send is refused with the reason, and **Use text** puts the text in its place. A scan has none, and the app says so.
- [ ] On Linux, with `poppler-utils` and `bwrap` installed, the same with a written path. Without them the PDF is sent all the same, with a plain tile.
- [ ] Drag a picture from the files panel onto the conversation, or choose "Add to message" in its menu. It is a tile then. A folder only gives its name.
- [ ] Scroll through a thread with many pictures. Nothing jumps while they load.
- [ ] Settings > General > Files in messages: another size, and "Keep the original size".
- [ ] Settings > the model > "Can it see pictures": No. A new picture is refused with a hint, and a line says that earlier ones aren't shown to the model.
- [ ] In a thread of a harness, add a text file and a picture and ask about both. Codex, OpenCode and Claude Code should know what is in them. **Pictures with the real OpenCode were never tried**, and with the real Claude Code only with a pretend model, so please look there first. With Claude Code, also name a file with `@` in the same message, and start one with a command such as `/review`: both work beside a picture.
- [ ] Choose a model of OpenCode that can't see, and add a picture. The message box says why it can't be sent.
- [ ] **With a real model:** ask what is in the picture. Then with a model that can't see: "Try without the pictures" answers.

## New: a panel over the whole window

- [ ] Open the files and click the button beside ✕, or press ⌘⇧M. They fill everything right of the thread list. Hide the list with ⌘B: they fill the window, and the window's own buttons stay free.
- [ ] Open a file: it stands beside the folders. Drag the edge between them.
- [ ] Go back with the line at the top, the button, ⌘⇧M and Escape. The width is the old one, and so is what you had typed.
- [ ] Send a message that needs a permission, and expand at once. The line at the top says that it waits. Answer it, expand again, and wait for the end.
- [ ] Do the same with the terminals. Escape goes to the program there, as `vim` needs it.
- [ ] Right-click a file and add its name to the message. The conversation is back.

## New: a connection that breaks while you send

- [ ] With a server on another computer, turn off the network, send a message at once, and turn it on again after a minute. The message is there once, or back in the message box, never both.
- [ ] Do the same with a message for the queue, and with one that you changed.

## New: a tidy thread list

- [ ] In the thread list, all words start on one line, from New thread down to Settings. Each action has an icon before it.
- [ ] Point at the actions at the bottom, and open Reports and Settings. They look like the rows of the threads.
- [ ] Drag the right edge of the list. Long titles show more. Double-click the edge: it has its usual width again. The width stays after a restart.
- [ ] Do it once with the files open, once with them expanded, and in a narrow window.
- [ ] **Settings > Appearance**: make the text of the thread list large and small. The icons follow.

## New: servers with a password or a key file

You need another machine. Tests can't log in with a real password.

- [ ] Without a machine: in `build/latest/bloodyharness --demo`, add `pass-box` (its password is `tea`), `fresh-box` or `new-logout-box`. They ask as real ones do.
- [ ] **Machines > Add a machine…**, type `you@box.local` or an address, and click **Test**. On the first connection the app shows the fingerprint and asks whether to trust it. Then it asks for your password.
- [ ] Type a wrong password first. It says so and asks again. **Show** shows what you type.
- [ ] Click **Add**. Installing the server and connecting ask nothing again.
- [ ] Turn the network off and on. It connects by itself, without a question.
- [ ] Close and open the app. The list says that the machine needs your password, and only a click there asks for it.
- [ ] Connect again and tick **Remember on this computer** below the password. Close and open the app: it connects without a question. The program Keychain Access shows an entry that starts with "BloodyHarness".
- [ ] After the next version of the app, connecting by itself may end in "needs your password". Click there: macOS asks whether the app may read the entry. Try Deny once: then the app asks you for the password.
- [ ] Open the form of that machine: **Forget password** removes the entry. Tick the box again, and then remove the machine: the entry goes too.
- [ ] Linux: the same with `secret-tool` installed. Without it, there is no box to tick.
- [ ] Open a folder of that machine as a project, and get a reply there.
- [ ] Add Claude Code or another harness there in Settings. It is found without its full path if a terminal on that machine finds it. **On another Mac, Claude Code may say that you aren't logged in**, because it keeps its login in the keychain, which stays locked for SSH.
- [ ] Linux: while a reply runs, close the app for a minute. The reply has gone on. If the app said before installing that the machine ends your programs, run the command that it shows there first.
- [ ] A cloud machine with a new `.pem` file: choose it as **Key file**. The app says that others can read it. **Let only me read it** solves that.
- [ ] A machine that works without anything still does.
- [ ] If you have them: a code from an app, a security key.

## New: one list for all machines

`build/latest/bloodyharness --demo` is enough for most of it.

- [ ] Threads and projects of all machines stand in one list. A project of another machine shows that machine's name, and + and ⋯ in its place while you point at it.
- [ ] Click a thread of another machine. Nothing else in the list moves, and the title says where it is.
- [ ] Point at a thread of another machine and use ⋯: rename, pin, archive and delete work without opening it.
- [ ] **Add a project… > another machine**, then choose a folder. The New thread page of that project opens.
- [ ] **Add a project… > Another machine…**: type only the address. The app asks about the fingerprint, your password and installing in turn, and then for the folder. **Cancel** on the way leaves no machine behind.
- [ ] A machine without accounts: New thread offers the harnesses that are installed there.
- [ ] **⌘N** starts a thread on this computer. **On: … ▾** chooses another machine.
- [ ] Turn a machine off. Its threads stay in the list, and one row says what is wrong. Nothing opens by itself.
- [ ] **Machines**: switch off "Connects when the app starts" for one, and restart the app.
- [ ] Filter, archive and ⌘K find threads of all machines.
- [ ] **⌘K** with a word that only stands in a message on another machine: the match names the machine, and a click opens it there. Turn a machine off: "Not searched" names it. In the archive, each thread of another machine says which one it is on.
- [ ] **Reports** adds up all machines. The filter and the table **Machine** tell them apart. **For: … ▾** chooses whose records are exported or deleted, and the question before deleting names the machine.
- [ ] **Settings > For: … ▾** shows the same page of another machine. Closing Settings leads back.
- [ ] Turn a machine off and restart the app. Its projects and threads are in the list at once, and nothing jumps when the others connect. A click on one of its threads says what is going on. Rename, pin and delete are grey.
- [ ] Turn it on again. A click on one of its threads connects it, and the thread opens.
- [ ] Settings, **On this computer**: switch off "Remember the lists of other machines". The folder `app/known` in `~/.bloodyharness` is empty then.
- [ ] After a release that changes the server: a machine with the older one is updated without a question, and a line says so. **Machines** shows both numbers before and the new one after. A release that only changes the app updates no machine. While a reply or a program in a terminal runs there, the list says "Updates after its work".
- [ ] Leave a reply or a terminal running, close the app, install the next release and open it. The older server on this computer goes on, and **Machines** shows "Update now…". Once nothing runs, a line says that it was updated, and nothing else is seen of it.

## New: updates

`build/latest/bloodyharness --demo` shows all of it with pretend harnesses. In the real app, **Update** really runs the command that it shows.

- [ ] **Settings > Updates** lists every machine with our server and the program of each harness, with the installed and the newest version.
- [ ] **Update…** shows the exact command first. **Cancel** and Escape change nothing.
- [ ] After an update, the row says from which version to which, and **Show its output** what the command printed. A thread of that harness goes on.
- [ ] While a harness writes a reply, it can't be updated.
- [ ] **Update all…** asks once for all machines, and says what it leaves out and why.
- [ ] **Once a day**: a dot stands beside Settings when something new is there, until you open the page.
- [ ] **Harnesses > Edit > Command that updates it** takes a command of your own.

## New: questions that wait across a restart

- [ ] Ask one of your own models for a command, and don't answer. **Settings > General > Stop the server… > Stop now**, then connect again. The thread shows at once that it waits for you, and the card asks again. **Allow** runs the command once.
- [ ] The same with an edit, and change the file yourself while no server runs. Nothing is asked then: the model hears that the file has changed, reads it again and goes on. That needs no yes, but it does ask before the next edit.
- [ ] The same with Claude Code, Codex or OpenCode. The reply says that the server was ended before you answered. **Continue** goes on in the same conversation. Look whether it asks again: the pretend ones can't tell us that.
- [ ] Leave a question until the next day. The card says when it was asked.

## New: icons on Linux

- [ ] Every sign is there: the arrows of the menus in the header, ⋯ and + in the thread list, the crosses that close something, the arrows of folders, the ticks in Settings and the stars of models. No empty boxes.
- [ ] Shortcuts are words, such as Ctrl+Enter.
- [ ] A reply with `→ ✓ ★ 漢字`: which of them show? `fc-list | grep -c DejaVuSans.ttf` says whether the font is there that helps out. `sudo apt install fonts-dejavu-core` adds it.

## New: containers

Nobody has tried this with a real Docker or Podman yet, only with a pretend one. **The first three decide whether containers may be called ready.** They need Docker (Desktop, OrbStack or Colima). For Podman write `podman` in place of `docker`.

**1. Two kinds of Linux on this Mac.** In a terminal:

```sh
docker volume create bh-data
docker run -d --name bh-debian -v bh-data:/data debian sleep infinity
docker run -d --name bh-alpine alpine sleep infinity
docker exec bh-debian sh -c "apt-get update && apt-get install -y ca-certificates"
```

- [ ] "Add a project…" > "A container…" lists `bh-debian` and `bh-alpine`. *Wrong: "There is no Docker or Podman", although `docker ps` works in a terminal.*
- [ ] Choose `bh-debian`. The question offers `/data, a volume` first and `~, in the container` second. *Wrong: no volume in the list, or a note about certificates.*
- [ ] Choose `~`, then Install. It says that your threads would be lost, and nothing is installed until "Install anyway". Take `/data` instead.
- [ ] Choose a folder, add an account, and chat. Close the app, open it again: the thread is there and goes on. *Wrong: "The server can't run", or an empty list.*
- [ ] `docker exec bh-debian ls /data/.bloodyharness` lists `bin` and `data`.
- [ ] The same with `bh-alpine`. It has no volume, so only `~` and "Another folder" are offered.

**2. A cut connection.** Start a long reply in `bh-debian`, then:

```sh
pkill -f "exec -i.*bloodyharness"
docker top bh-debian
```

- [ ] The app says "Reconnecting…" and connects again within a minute. The reply is whole. *Wrong: it ends in the middle. Then our server ended with the connection.*
- [ ] `docker top` shows `bloodyharness-server` once as the server, and `bloodyharness-server connect` once for each app that is connected. Wait a minute and look again. *Wrong: more `connect` lines after each cut. They are bridges that stayed behind, and with them the server never ends when idle. Write down how many cuts and how many lines.*
- [ ] Close the app during a reply, wait, and open it. The reply is whole.
- [ ] The same with Podman, if you have it.

**3. On a Linux machine over SSH.** On that machine, with a user who may use Docker:

```sh
docker run -d --name bh-far -v bh-far-data:/data debian sleep infinity
```

- [ ] "A container…" > "Another machine…", enter the address. The list has `bh-far`. The machine itself doesn't show in the list on the left, and `~/.bloodyharness` isn't made on it.
- [ ] Install, chat, and turn the network off and on during a reply. It is whole afterwards. Then `docker top bh-far` on that machine, as in 2. *Wrong: a `connect` line for a connection that is long gone.*
- [ ] The same through a machine in between, if you have one.
- [ ] A user who may not use Docker: "The containers can't be looked at", with Docker's own words below it.

- [ ] `docker stop bh-far`: the app says "Stopped" and never starts it by itself. After `docker start bh-far` it connects.
- [ ] Stop it again, then "Start…" in the list. It asks first. After "Start" it runs and the app connects. *Wrong: it starts without a question.*
- [ ] `docker pause bh-far`: "Paused", without a button that changes it. `docker unpause bh-far` brings it back.
- [ ] `docker rm -f bh-far`: "Not there now", and its threads stay in the list. Make it anew with the command from above: "Was made anew" and "Install again…".
- [ ] `docker rm -f bh-debian` and make it anew with the same volume: it connects, and says nothing. *Wrong: it asks to install, or the threads are gone.*
- [ ] Add a second container with `-v bh-data:/data`. Before installing, the question says that `bh-debian` has the volume too.
- [ ] A dev container of VS Code with a `remoteUser`: the list says "as" and that name.
- [ ] Machines > "Only for its containers" shows and hides the machine around them.

**Afterwards**, if you want to remove all of it with its threads:

```sh
docker rm -f bh-debian bh-alpine && docker volume rm bh-data
```

## New: a sandbox for commands (macOS)

Settings > Permissions > Sandbox. It is off at first.

- [ ] "In the project" shows three more choices. Ask a model in a project to run `touch ~/bh-test`. The question says "in the sandbox". After "Allow", it fails, and the model says that it ran in a sandbox. *Wrong: the file is there.*
- [ ] Again, with "Run outside of the sandbox". The file is there. Remove it.
- [ ] Let the model build and test a project of yours, commit, and `git fetch` over SSH. *Wrong: something fails that you think should work. Please say which program.*
- [ ] "Ask only to leave it": tests and builds run without a question, and leaving still asks.
- [ ] With "Never ask", let it run `touch ~/bh-test` and write the same file with its own tool. Neither works, and nothing asks.
- [ ] Let it run `mktemp` and `echo x > .mcp.json`. The first names a folder that begins with `bh-c` and is gone afterwards. The second fails.

## New: a data folder that isn't there

Use a folder that you don't need, not the one with your threads.

- [ ] Settings > General > Data folder: type `~/bh-disk/chat`. Without `~/bh-disk` it says that this isn't there. Make `~/bh-disk` and save again. The folder is there at once.
- [ ] Stop the server, start the app again and write a message. Then rename `~/bh-disk`. After about 10 seconds the app names the folder and says that its disk may not be connected. Nothing new is at the old place.
- [ ] **Try again** says the same. Rename it back: after a few seconds your thread is there, without a click.
- [ ] Rename it once more, and take another folder with **Choose another folder…**. Afterwards, leave the field in Settings blank for the usual folder, and restart the server.

## New: work goes on after a logout (Linux)

- [ ] Settings > Machines. A Linux machine that ends your programs at logout has the line **Keep running after logout…**. Others don't. `loginctl show-user -p KillUserProcesses` there says `yes` or `no`.
- [ ] It shows the command. **Run it** changes the line to **Keeps running after logout**, and there **Stop this** takes it back.
- [ ] With it on, stop the server of that machine, connect again, start a long reply, and quit the app. After a minute the reply is complete. *This has never been tried on a real machine.*

## Persistent agents that delegate work

You need two persistent agents in one group.

- [ ] Turn on commands for the first one, and ask it to delegate something to the second. A card asks you, and a thread of the second begins. *Wrong: it runs `delegate_task` as a command.*
- [ ] The card offers **Allow** and nothing like "Always allow".
- [ ] When the task is done, nothing happens in the first thread. The sidebar counts the task among those that need you. Its thread has a bar with **Pass on** and **Don't pass on**, and the card in the first thread has **Pass on its report**.
- [ ] Click **Pass on**. The report comes to the first thread, and a reply begins there.
- [ ] Have it delegate something else and choose **Don't pass on**. Ask the first persistent agent how that task ended: it doesn't know what it said.
- [ ] Ask for a change to the same work. The card says "going on in the thread …", and no new thread begins.
- [ ] Open a new thread of the first persistent agent and ask which threads it can reach. It names the task.
- [ ] Do the first two with the first persistent agent on OpenCode, on Claude Code and on Codex. There is one card for each task, and the harness asks nothing about it itself.
- [ ] On Claude Code, wait three minutes before you click **Allow**. The reply still waits, and goes on after the click.
- [ ] On Claude Code or Codex, tell it to have a subagent call `delegate_task`. No card asks you, and nothing begins.

## Not in this version

A terminal doesn't open links that a program hides behind other words.


The rest of the [small features](phases/small-features.md) is planned.

## On Linux

**The app.** It works on Arch Linux, as the user reported on 2026-12-28. Ubuntu wasn't tried. What we expect of each part is in [Linux](phases/linux.md#what-we-know).

- [ ] `scripts/app-on-linux.sh` says what is missing, with the line that installs it. Run that, then the script again. It ends with where to copy the menu entry. *Send me what it prints if it fails.*
- [ ] Start `build/BloodyHarness/bloodyharness` in a terminal. A window opens, with a title bar that moves and closes it. *Wrong: it ends at once. Then the terminal says why.*
- [ ] On GNOME, quit and start it with `BLOODYHARNESS_WAYLAND=1` in front. Which of the two looks sharper, and has it a title bar?
- [ ] Copy the menu entry and start the app from the menu. It has our icon there and in the dock. Ask a model for a command that only your shell's setup finds, such as `node` from nvm. *Wrong: "command not found".*
- [ ] Click a link in a reply: the browser opens. "Show its folder" on a file opens the file manager.
- [ ] Type a letter with an accent, copy text out of the app and into it, and change the desktop between dark and light.
- [ ] Settings > Appearance lists your fonts.
- [ ] Open a terminal in a project, run `top` and `vim`, and make the panel wider.

**The server.** This tests the server only. It uses new folders under `/tmp`, and leaves `~/.bloodyharness` and `~/.ssh` alone.

1. On the Mac, make one file with the whole project and its history: `git bundle create bloodyharness.bundle main`. It doesn't contain `.bloodyharness/`, so none of your keys.
2. Copy it to the Linux machine and run `git clone -b main bloodyharness.bundle bloodyharness`.
3. Install Blood there, and `openssh-server`, `netcat-openbsd` and `procps`.
4. Run `scripts/test-on-linux.sh` in the new folder. It takes a few minutes, and prints a few lines with PASS or FAIL. Send those back, and `/tmp/bloodyharness-linux.log` if something failed.

## Reporting a problem

Say what you did, what you expected and what happened, with the first line of `build/latest/VERSION`. A screenshot helps.
