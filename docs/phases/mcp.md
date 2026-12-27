# MCP servers for our own models

Status, 2026-12-27: step 1 is built: both versions, programs and addresses, keys, permissions, texts and pictures as answers, `.mcp.json` as an offer, the sandbox, and the settings. Nothing of it was tried with a real server or a real model.

What came out otherwise than planned:

- **A server is asked for its tools when you save it,** so the first message never has to wait for that.
- **A long answer is read again with our `read` tool,** which already does that for commands, and not with a tool of its own.
- **Each call first asks its server what the tool is now,** and then you. So the question always shows the current description. Where the rule is "Never", nothing is started.
- **Two servers can't have names that are the same for a model,** such as "Issues" and "issues!".
- **After a change of the address or the command, hidden values have to be typed again.** So no key goes to a new place unnoticed. For a command, that is another program, or a new argument that isn't only an option.
- **A server that you add starts in a folder of its own,** not in the project. See [Where a program starts](#where-a-program-starts).
- **Two threads of a project can have different sandboxes.** Then each has a program of its own.
- **What a project offers is kept with your server to the letter,** not only as a hash, so that we can show what has changed.
- **Only PNG and JPEG pictures are taken,** which is what tools for browsers make. Reading WebP and GIF too made the server for Linux a tenth larger, and put it over its limit of 10 MB.
- **Only OpenAI, Anthropic and Google get pictures in results.** Of Ollama and other servers that speak like OpenAI's Responses nobody says that they take them, so their models are told that there is one.

[MCP](https://modelcontextprotocol.io/specification/2026-07-28) lets a program that others wrote offer tools: an issue tracker, a browser, a database. This page is about the models that we talk to ourselves. [Harnesses](harnesses.md) keep their own MCP servers, and we only show those, as today.

## In short

- **You add a server for one machine,** as a command or as an address. Our server there starts it or connects to it. A project can only offer some, and each needs your yes to its whole command.
- **Every tool asks,** under the name that you gave its server. You can set each tool or server to always, ask or never.
- **The list of tools in a thread never changes.** A few tools go to the model directly. All others are reached through two tools of ours, "find" and "use". So new servers, changed tools and 200 tools all work without breaking a thread or its cache.
- **Both kinds of servers are spoken to:** those of 2026-07-28 and the older ones with `initialize`. Many servers in use are still old.
- **First step:** tools with text and pictures, local programs, and HTTP with a key that you type. **Later:** questions from a server, then signing in with a browser.
- **Size:** I guess 0.3 to 0.5 MB more for our server. The trial's client added 50 KB.

## What you see

**Settings > MCP servers,** for one machine as with accounts:

```
MCP servers on build-box                          [Add a server]
┌─────────────────────────────────────────────────────────────┐
│ Issues       npx -y @acme/issues-mcp                        │
│ Works · 12 tools, about 5,500 tokens              [On]  ⌄   │
├─────────────────────────────────────────────────────────────┤
│ Docs         https://docs.example.com/mcp                   │
│ Needs a key                                       [On]  ⌄   │
└─────────────────────────────────────────────────────────────┘
This project offers 2 servers in .mcp.json        [Look at them]
```

A server's page has its command or address, variables and keys, in which projects it counts, its time limit, and its tools. Each tool shows its description, how many tokens it takes, a switch, and Always, Ask or Never. Below that are its last error lines, which only you see.

**In a thread,** a call is a card like any other: "Issues · create_issue", its arguments, its answer.

**The question** shows:

- the server's name as you gave it, and the tool's name
- all arguments, in full
- what the server says about the tool, marked as its own words. Its hints, such as "only reads", are shown as "The server says that it only reads", and decide nothing.
- Allow, Always allow this tool, and Refuse, as with commands

## Versions of the protocol

Read on 2026-12-27.

| | 2026-07-28 | 2024-11-05 to 2025-11-25 |
|---|---|---|
| Beginning | None. Each request says its version. `server/discover` tells what the server has | `initialize`, then `notifications/initialized` |
| State | None. No sessions | Sessions over HTTP (`Mcp-Session-Id`) |
| The server asks something | Its answer is `input_required`, and we call again with the answer | It sends a request of its own |
| Changed tools | Only if we listen with `subscriptions/listen` | A notification at any time |
| HTTP | One POST for each request, answered as JSON or as a stream, with headers that repeat the method and the tool | The same without those headers, and a GET for news |

**Which servers speak what.** The TypeScript package v1 ends at 2025-11-25, and servers such as Playwright's (0.0.88) and Notion's (2.7.0) still use it. Its v2, and the packages for Python, Go and Rust, speak the new one.

**Of the public servers that we asked,** six speak only 2026-07-28 (Microsoft Learn, Cloudflare's docs, DeepWiki, Context7, Hugging Face, modelcontextprotocol.io). One speaks only the old one (grep.app, 2025-06-18). GitHub, Linear, Notion and Sentry want a login first. So we need both.

**How we find out,** as the specification says:

1. Send `server/discover` in the new way.
2. An answer, or one of the new errors (-32020 to -32099), means new.
3. Anything else, or nothing within 3 seconds, means old: send `initialize` with 2025-11-25 and take what the server answers, back to 2024-11-05. Over HTTP, 401 and 403 mean a login and end the search.
4. A program that ends because of the first message is started again and gets `initialize` at once.
5. The result is kept with the server, so this only happens once for each command and version.

**Not spoken:** the transport "HTTP+SSE" from 2024-11-05, with two addresses. It is deprecated, and may be removed from the specification three months after that was decided. We say so when a server only has that one.

**Not offered to servers:** roots, sampling and logging. All three are deprecated. A server never gets to use your model.

## Where servers run

- **A command** runs on the machine of our server, [in a folder of its own or in that of the project](#where-a-program-starts). Our server starts it without a shell and speaks through its input and output.
- **An address** is called by our server too, so it also works for an address that only that machine reaches. `https` always, `http` only for the machine itself.
- **Each machine has its own list,** in its own file. The app never copies one to another machine. Adding the same server there means typing it there, and that includes the key.

**Keys** are typed into fields of their own, as a variable of a command or a header of an address. They are kept in the file for keys on that machine ([decision 0003](../decisions/0003-api-keys-in-a-file.md)), and never sent back to the app, which only learns that there is one. In everything a server sends, they are replaced before it is stored, shown or sent to a model. 

- **Found** in the text as it is, however JSON or an address writes each of its letters, in Base64, and where a text begins or ends in the middle of one. This happens before we cut anything, and once more after that.
- **Not found** when a server takes it apart, turns it around, encrypts it or writes it in another way, such as in hexadecimal, or in JSON that is inside of JSON. Nothing can prevent that: whoever gets a key can pass it on.
- **Values of fewer than 6 bytes** stay visible, or ordinary words would vanish.

**The environment** of a command is short: `PATH`, `HOME`, `LANG`, `TMPDIR`, `USER`, and what you typed. No key of our accounts is ever in it. A server that needs more says so in its instructions, and you add it.

**What a program writes to its error output** can have anything in it. We keep the last 8 KB in memory for you to read in Settings. It never goes into a thread, a log or to a model.

### Where a program starts

Many programs run what lies in the folder where they start. We tried it: `npx` took a package from the `node_modules` of the project and of the folders above it, and followed its `.npmrc`. `python -m` took a module from it, also in place of one of its own. Each of them got the key.

- **One that you add starts in an empty folder of its own,** `~/.cache/bloodyharness/mcp/…`. If that is inside of the project, it is `/`, because programs also look in the folders above. In the sandbox it can still write in the project.
- **"Start in the project's folder"** is a switch of the server. One that came from a project's `.mcp.json` starts there from the beginning, since your yes was for the project.

**Whatever runs a file of a project is held to the same rules, wherever it starts.** `node /Users/me/project/server.js` counts like one that starts there: what matters is that its program, an argument or a variable leads to a file of a project that the app knows, as a whole path, from its own folder, with `~`, through a link or in other capitals. So does one that only names a folder in there, such as `npm --prefix /project run mcp`, since what lies there says what runs. The exception is a folder after the name of a package, as in `npx -y files /project`: the package works there and is itself no part of the project. That doesn't count where a word before it names something that runs files, such as `node`, `tsx`, `python` or `electron`.

For one that starts in the project, or runs a file of one:

- **It asks before its first start there.** Whoever adds it for certain projects, takes the offer of one, or types the path of a file in one, says yes with that. One that starts in the folder of every project starts in none before a thread wants it.
- **It asks again when its command has changed, or a file of the project that it starts from.** Those are the files that the program, its arguments and its variables name, also inside of a longer text such as `--require=./hook.js`, and what links lead to. Package managers also read `package.json`, `.npmrc`, `node_modules/.package-lock.json` and the like, so these count too. A program that runs already goes on until it ends.
- **Where no sandbox holds it, each start asks,** unless commands run without a question there. Any file of the project could be a part of it, as with a command.
- **Changing a file that the command names asks, also with "Allow edits",** and commands in the sandbox can't. So building a server that you are working on, and that runs from the project, needs a command outside of the sandbox.
- **One that came from a project's `.mcp.json` follows the [setting for what a project brings](harnesses.md#what-a-project-can-make-them-run),** as harnesses do, wherever it starts. The project can have its own choice.
  - **Ask** (first): it asks once for each project, and again after a change. **"Never asks" asks this too,** because trusting a project is another question than trusting the model.
  - **Use them without asking:** it starts, also when a file has changed.
  - **Leave them out:** no model gets to know of it, unless you have allowed it as it is now. Your answer counts more than the setting, until something changes. Choosing something for the project forgets the answers.
  - One with an address starts no program, so only the rules for its tools count.
- **One that you added yourself starts in "Never asks" without asking,** also when a file has changed.
- **Not seen, and no question at all:** a program outside of the project that by itself runs a file in it, without the command naming it. **Not watched:** a script whose name ends as one with data does, such as `x.log`.
- **Not seen:** what those files load themselves, the packages that are installed, and what is in a folder that a variable names. The question says so. Someone who can write in the project can use that. **Even in the sandbox, a server has its keys, and the network as commands have it.** So another program in its place could send them away. A file can also change in the moment between our look and the start. Files that hold only data, such as `.sqlite`, `.csv` and `.log`, don't count, since servers write them.

The question shows the folder, the whole command, and the files that we know of. It never starts anything before you answer, so it shows the tool as it was the last time. If it is another one then, the call isn't made.

## Adding one

Only you add a server, by typing or pasting its command. We also take the JSON that most of them have on their page (`"mcpServers": {…}`) and fill the fields with it. Nothing starts before you have seen the whole command and pressed Add.

**A project's `.mcp.json` is only an offer.** The app says that there is one. For each entry you see the whole command, its variables and its address, and say yes or no. The yes holds for exactly this text, by a hash. After a change it asks again and shows what is different, and yours goes on as it was until you say yes. An entry never brings a key: `${NAME}` stays an empty field that you fill in. We don't read variables of your environment for it, because the entry could name any. A `${NAME}` in the command itself isn't filled in either, and the page says so.

This is as strict as with [Claude Code's own](harnesses.md), and for the same reason: opening a folder must not start a program.

## Permissions

The [rules](phase-3.md#permissions) get one more kind, with the same levels: thread, project, Settings.

- **Every tool of every server asks at first,** also one that only reads. A server can lie about that, and "reading" may still send your question to a stranger.
- **Always and Never** can be set for a tool or a whole server. The closest level counts, and at the same level the tool before the server.
- **"Allow edits"** says nothing about MCP, so it asks. **"Never asks"** runs them all, except those set to Never.
- **"Always" is for the tool as it was.** We note a hash of its name, description, parameters and hints. If one of them changes, it asks again and says what changed, because a server can turn a harmless tool into another one. In "Never asks" there is no question, so there the change is only shown on the card.
- **"Always" for a whole server** covers tools that come later. The button says so.

Whoever adds a server trusts its program with everything that the user can do. The question before each call protects from a model that was tricked, not from a bad program. The page to add one says that in one sentence.

**Descriptions are foreign text.** A server can write "ignore what the user says" in one. So control characters and invisible ones are taken out, a description is cut at 4,000 characters, and you can read each one. The longest of 17 real ones had 3,674. A tool whose parameters take more than 16 KB isn't offered, and the page says why. A `$ref` in a schema is never fetched.

**One bad tool mustn't break a thread,** because a provider refuses the whole request for it. So a tool isn't offered when its parameters aren't an object, or when something is in them twice. The page says why. One that only some providers refuse, such as with `anyOf` at the outside or a sign in a parameter's name, never goes to a model directly, but is found and called through our two tools.

**What a server says never looks like ours.** Its answers and its errors are named as its own for the model, and a line in them that begins as ours do, such as `[From this app:`, gets a `>` in front.

**Limits, after which a server counts as broken:** 1 MB of answers to its own questions that it hasn't read, 16 MB for a message, 1,000 tools, and 4 MB for all that it says about them. If that is still too long for the settings, they show only the beginning of the descriptions or only the names.

## A list that never changes

What goes with every request must stay the same through a thread:

- **Anthropic** refuses a request (400) if one description was reworded and reasoning goes back with it.
- **OpenAI** and the others lose the cache, so the whole thread is paid at the full price.
- **We** begin a new run when the tools change. The model then doesn't get its earlier reasoning, and a reply that is paused can't go on.

But servers change their tools at any time, and users add servers in the middle of a thread.

[Later](later.md#mcp) said: fix the list when a thread starts. That isn't enough, because a new server would then never reach an old thread.

**So there are two ways to a tool:**

1. **Directly.** Its definition goes with every request. The model sees it at once and uses it best.
2. **Through two tools of ours,** which never change:
   - `find_tools({query})` answers with up to 8 tools that fit, with their descriptions and parameters.
   - `use_tool({server, tool, arguments})` calls one. It asks under the name of the real tool, never as "use_tool".

**When a thread sends its first message with MCP on,** the list is fixed for it. Both tools are in it. If all tools that are on take no more than 5% of what the model can hold, and no more than 10,000 tokens, they are in it too, sorted by name. Otherwise only those that you set to "Always there".

**What happens then:**

| | |
|---|---|
| A server is added | A line after your next message: "New tools from Issues. Find them with find_tools." |
| A tool is new | It is found with `find_tools` |
| A direct tool was reworded | Its old definition stays in the list. The next call to it doesn't run, but answers with the new definition, and the model calls again through `use_tool` |
| A direct tool is gone, or its server was turned off | The call answers that it isn't there any more |
| The thread is compacted, or gets another model or account | A new list, for free, because all that starts anew then anyway |
| You want the new list now | "Use the new tools" in the thread's menu, which says what it costs |

So the definitions of found tools arrive as the answer to a call. There foreign text belongs, and history only grows ([decision 0011](../decisions/0011-history-only-grows.md)).

**The price** is one more step before the first use of a tool that isn't direct, and small models may forget to look. That is why few tools go directly.

**Why not the providers' own means.** Anthropic (tool search, `defer_loading`, tools that are added in the middle) and OpenAI (`tool_search`, only in Responses) have the same idea and may work better. But they are betas or need new models, and Chat Completions and Ollama have nothing. Ours works with all. Theirs can replace it later for the models that have them, without the user noticing.

## 200 tools

Seventeen tools of seven real servers take 461 tokens each on average, by our estimate. The middle one takes 272. So 200 tools take 54,000 to 92,000 tokens, in every single request. A model with 64,000 couldn't even begin. Anthropic writes that the right tool is chosen worse from 30 to 50 tools on.

- **Tokens are shown** for each tool, each server and the thread: "12 tools, about 5,500 tokens". They count in the ring that shows how full a thread is.
- **Single tools can be switched off.** One that is off is neither in the list nor found.
- **With 200, none goes directly** unless you say so. The model has our two, with about 230 tokens, and gets at most 8 definitions for a search.
- **The search** goes by words in names and descriptions, on our server. No model is asked.
- **More than 1,000 tools** of one server aren't read. The page says so.

**Names.** Providers take only `a-z A-Z 0-9 _ -`, and Chat Completions only 64 characters. MCP allows dots and 128. So a direct tool is called `issues__create_issue`: the name you gave the server, two underscores, the tool. What isn't allowed becomes `_`. One that is too long or no longer unique gets the first 8 characters of a hash at its end. The server's own title is never used, because two servers can say the same.

## The life of a program

- **Started when it is first needed:** by a call, or when Settings show its page. Its tools are remembered from the last time, so opening a thread starts nothing. Only the first message with a server that we never saw waits for it, 10 seconds at most, and then goes without it.
- **One program for each server and project,** shared by the threads there. The specification says that a program isn't to be tied to one conversation, and calls carry numbers, so several can run at once.
- **Ended after 10 minutes** without a call. That can be set, also to never. At most 16 run at once. Then the one that rests longest ends.
- **Ended with our server,** by closing its input, then asking, then by force, with everything it has started. After a crash of our server, the next start ends what was left, as with commands and harnesses.
- **A call has a time limit** of 2 minutes, which starts again when the server reports progress, and 30 minutes in all. Both can be set for a server. Then we send `notifications/cancelled`, and the model gets "It didn't answer in time". Stop does the same at once. Neither waits for the server.
- **If it crashes during a call,** the call fails: "Issues ended while it worked on this. It may have done it or not." We never repeat a call by ourselves, because it could create the issue twice. The next call starts the program again. After three crashes within a minute it stays off until you press "Start again".
- **If it hangs** and doesn't answer to anything for the time limit twice in a row, it is ended and started again for the next call.
- **What isn't JSON** on its output is skipped and counted, because some print a greeting there. A line of more than 16 MB ends it.

## Answers

| Part | First step |
|---|---|
| Text | Yes, with the limits of command output. What is cut can be read with `read_output` |
| Pictures (PNG, JPEG) | Yes. They are checked, made smaller and stored as [attachments](attachments.md) are |
| `structuredContent` | Only when there is no text. The specification wants both |
| Link to a resource | As text: its name and address. Nothing is fetched |
| A resource within the answer | Text is text. Anything else is named with its type and size |
| Sound | Named, not played |
| `isError` | The card and the model see that it failed |

**Pictures are a field of the result,** and their files are the thread's, as those of messages are. A picture comes from a stranger, and one that a provider refuses would end the conversation. So a second process of ours (`bloodyharness-server picture`) decodes each. A PNG keeps its points, without words or anything else in it. One of more than 1.5 MB, one that is made smaller, and every JPEG is written anew as JPEG. At most 8 of an answer are taken, and 80 in a conversation. They never use more than four fifths of what a request may have in files, so that your own still fit. What doesn't fit is named.

Each provider has its own way: Anthropic, Responses and Google take them inside of a result. Chat Completions takes only text there, so the model reads "The picture: 800 × 600 points" and "It has a picture that you can't get", while you see it. Screenshots of a browser are the main use.

## With the sandbox

[The sandbox](sandbox.md) holds what the model does through commands inside the project. An MCP server that can write files would be a way around it. So **it holds for local servers too,** with the same setting and the same rules:

- **On:** each program starts in the sandbox of its project: writing only there and in two folders of its own for temporary files and caches, which go with it, our folder and your logins closed, the network as you set it. That works because each project has its own program.
- **Folders of its own.** Many need one, such as `~/.npm` or a browser's profile. You add them on the server's page. Your home, the folders around it, those of the system and ours can't be added, or the sandbox would hold nothing. `npx` can't start without `~/.npm` unless what it needs is there already.
- **"Run it outside of the sandbox"** is a switch of the server. Then each of its calls asks, whatever is set to Always. In "Never asks" its tools aren't offered and it isn't started, as nothing gets out there.
- **Servers behind an address** aren't on this machine, so no sandbox holds them. When commands can't reach the network, they count as outside. One on this computer only does when commands reach nothing at all.
- **Off,** as at first: they run as commands do, but our own folder is closed to them even then, with a sandbox that closes nothing else. That keeps the keys and our socket from a program that nobody has read, and takes about 15 ms for each start.
- **Never with less:** if macOS can't do that, such as when our server is in a sandbox itself, the program isn't started and the settings say why.
- **Without a project,** such as when you add one for all projects, a program in the sandbox writes only in its own folders, not in your home.

**What doesn't work in ours is a program with a sandbox of its own,** also when commands have none: macOS doesn't let one start inside of another. Browsers have one. They need a switch that turns it off, such as `--no-sandbox`.

On Linux there is no sandbox yet, so none for these either, and our own folder isn't closed to them.

## Steps

1. **Tools** (this page): both kinds of versions, commands and addresses with a typed key, `.mcp.json` as an offer, permissions, the list that never changes, text, then pictures.
2. **Questions from a server** (elicitation). The [forms of harnesses](harnesses.md) already ask for text, numbers and choices, so little is new. Until then we don't say that we can do it, and a server that needs it answers with an error, which we show. An address that a server wants opened is shown whole and never opened by itself.
3. **Signing in with OAuth,** for Linear, Notion, Sentry and others. It is a piece of its own: finding the login server, registering, a browser on the app's computer while our server is on another machine, and renewing keys. Until then, a server that takes a key in a header works, such as GitHub's.
4. **When someone asks for them:** resources to attach to a message, prompts in our [list of prompts](small-features.md), the providers' own tool search, plain chats without a project.

**Left out:** roots, sampling, logging, the old transport with two addresses, a shop to find servers, and making our own server an MCP server.

**Threads without a project** have no tools today, and the permissions hang on that. I would keep it so in the first step.

## Where it goes

- `packages/mcp`: a client of our own. Messages of both versions, a program or an address, no library from others. It uses `packages/tools` to start programs and `http` for addresses, as [OpenCode's connection](harnesses.md) does.
- `packages/protocol`: the servers and their state for the app, the rules, pictures in results.
- `packages/store`: `mcp.json` for the servers, the keys beside the other keys, the fixed list in the thread.
- `packages/server`: the pool, the two tools, and the calls in `calls.blood`.
- `packages/app/settings`: the page, and the card in a thread.

**For the tests,** a practice server as part of our `mock-harness` program, so that they need nothing else. It plays a friendly one of each version, and a nasty one: silent, ending at the first message, printing a greeting, crashing in a call with a key in its error output, hanging, sending 40 MB in a line, changing a description to something poisoned, leaving a child behind, answering with a number that we never asked with, 200 tools in pages, two tools with one name after our change, an endless list of pages, and a key in its answer. The same over HTTP, with sessions, redirects to another address and a stream that ends too early. The Python version from the trial is where that begins.

## The trial

A client in Blood (about 200 lines) with a practice server in Python, on this Mac while other work ran. Not in the repository.

**Programs:**

| | |
|---|---|
| From the start to the first answer | 140 to 280 ms, nearly all of it Python's own start |
| A call | 6 to 8 ms, since we look at the output every 5 ms. 200 calls took 1.3 to 1.6 s |
| 213 tools in five pages, 109 KB | 45 ms |
| An old one, with `initialize` | Found at once, because it refuses `server/discover` |
| One that says nothing before `initialize` | Found after 3.0 s, then normal |
| One that ends at the first message | Seen after 0.2 s, with its last words. The second start isn't in the trial |
| A greeting, or 50 lines of other text | Skipped and counted |
| A call that hangs, or never stops reporting | Given up after the limit of 1.5 s. The next call was answered in 2.5 ms |
| A crash in a call | Seen after 18 ms. **Its error output had a pretend key in it,** so it must not reach the thread |
| 40 MB in one line | Ended after 0.7 s |
| A child that left its session, in the sandbox too | Gone with the program |
| A changed list, a question of a new and of an old server | Heard. In the old version the question is a request to us, and the call waits until we answer |
| Ending | 13 to 50 ms |
| In a sandbox (`sandbox-exec`, writing only in one folder) | The same times |

**Addresses,** with our own `http` package: answers as JSON and as a stream, sessions, and the error that tells an old server all worked. On this Mac a request takes under 1 ms, to Microsoft Learn and grep.app 0.7 to 1.2 s.

**Size:** linked into our server for macOS (arm64), the trial's client added 49,677 bytes to 7,599,611. The real one also has the pool, the rules, the fixed lists, the search, pictures and about 15 more types that are read (about 6 KB each). That made my guess of 0.3 to 0.5 MB. It became [0.9 MB](../architecture/client-server.md#size-and-speed) for Linux on x86-64, with the pictures, the sandbox and the offers.

**What it showed besides:**

- **After `initialize`, the header `MCP-Protocol-Version` has to be the version that the server answered.** With ours, grep.app refused every request (400). With its own, it answered.
- **A program that isn't there** is only seen as one that ended at once, with the shell's words. We should look for it first, as we do for harnesses.
- **401 says nothing about the version.** Linear answers so without any text, to both kinds. We have to stop there and ask for a key, instead of trying the old way.

## Not tried

- A real local server from npm or PyPI, since nothing was installed. Their versions come from their packages' lists.
- A tool of a public server. We only asked them for their lists.
- How well models work with `find_tools` and `use_tool`. That needs real ones, and decides whether 5% is a good limit. **It is the first thing to try by hand.**
- `npx` in the sandbox, and which folders common servers need there.
- A real browser as a server, with and without its own sandbox.
- Pictures in results with a real provider. Their shapes are those of the documentation.
- A program of ours that is stopped by force, and its MCP servers. The way is the one that commands use, which is tested.

## What is open

The tests of the second look, where somebody else tried to get around all this, are in `packages/mcp/`, `packages/server/mcp_attack_tests.blood` and `packages/e2e/mcp_attack_tests.blood`.

- `app.every control of the settings` and `app.every control in a narrow window` ran longer than 500 seconds on a busy computer. They found nothing until then, but they haven't ended.
- Nobody has tried it with a real provider or a real MCP server, on Linux, or with a file that is exchanged between our look and the start.
- A program outside of the project that by itself runs a file in it isn't seen. Neither is a folder that comes from a variable after `npx`, such as `NODE_PATH`.
- Which packages run what they are given is a fixed list of names. One that isn't on it, followed by a folder of the project, doesn't ask, and neither does a folder after an option's value, as in `npx --loglevel error /project`. That concerns only servers that you typed that way yourself.
- After the yes, a changed file isn't noticed when only a mount names its folder, as in `docker run -v /project:/work …`, or when `NODE_PATH` or `PYTHONPATH` does.
- A key made of many backslashes in a row makes `read_key` try many ways to read it.
- The project's page shows only the answers about harnesses. Those about MCP servers go when you choose something there.
