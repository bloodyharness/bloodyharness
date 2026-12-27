# Images and files in messages

Status: designed 2026-12-26. Steps 1 to 3 are built: [text files](#text-files-as-built), [pictures](#pictures-as-built) and [PDFs](#pdfs-as-built). The rest is a plan. For the [questions](#questions) we go by defaults until you answer.

## What it does

You add pictures, PDFs and text files to a message: paste them, choose them with a button, or drop them on the window. They show as small tiles above the message box and in the message. The model sees them for as long as they are part of the conversation.

For a file of the project, naming it with `@` will be better: the model reads it with its own tool, and its newest text. Attaching is for everything outside a project.

## Where the bytes are

`data/files/<thread>/<id>.<ending>`, beside the thread and never inside it. The thread only has an entry in `Message.attachments`:

`Attachment { id, name, media_type, bytes, tokens }`, for a picture `w`, `h` and `is_smaller`, and for a PDF `pages`, `is_locked`, and `w` and `h` of its first page.

- **A new field of the message, not a new kind of part.** An app or server from before can't read an unknown kind of part and would lose the thread. It skips an unknown field.
- **A file never changes once it is sent.** What was sent stays as it was ([0011](../decisions/0011-history-only-grows.md)), so each picture is made ready once, before it is first sent, and that version is the one kept.
- **Name:** only for showing. The server makes the ID, and the name never becomes a path.
- **Before sending,** a file waits in `data/files/new/<id>` and belongs to a draft. What no draft or thread names is deleted a day later, and at the start.
- Files are `0600`, like everything else. There is no `.bak`. A missing or damaged file costs only itself: the tile says so, and the model gets a line of text in its place.

## Making a picture ready

The app does it, so that a large photo needn't travel to a remote server. The server checks the result again, because it can't trust a client.

1. Read its kind from its first bytes, never from its name.
2. Turn it as the photo says (EXIF). Blood's decoder leaves that to us.
3. Make it smaller if a side is over **2,000 points**. This is a setting.
4. Write it anew, as PNG if it was one, otherwise as JPEG at quality 85. If PNG gets over 3.5 MB, JPEG too. Writing it anew also drops everything else in the file, such as **the place where a photo was taken**.

2,000 fits everywhere: Anthropic refuses more than 3,000 with over 20 pictures in a request, and scales down to 2,576 or 1,568 itself. OpenAI's older models take 2,048. 3.5 MB become 4.7 MB as base64, below Bedrock's 5.

Tried with Blood's `image` package on this busy Mac: a picture of 5000 × 3000 took 36 ms to read, 75 ms to make smaller and 7 ms to write as JPEG (20 as PNG).

## Limits

| What | Default | Setting |
|---|---|---|
| Longest side of a picture | 2,000 | 512 to 8,000 |
| A picture before it is made smaller | 20 MB and 30 million points | No |
| A picture as it is sent | 7 MB and 8,000 points a side | No |
| A PDF | 20 MB | 1 to 45 MB |
| A text file | 256 KB | 16 KB to 1 MB |
| Files in one message | 20 | No |
| All files in one request | 20 MB, 27 MB as base64 | Yes |

The last one matters most, because every request sends all files of the conversation again. When a new file doesn't fit, sending is refused with the sizes, and the message stays in the box. Compacting makes room. 27 MB is below the smallest limit of the providers we have, which is 30 MB for Claude at Google Cloud. Bedrock, which we don't have, takes 20.

## What each API takes

Read on 2026-12-26. Nothing here was tried with a real provider.

| | Pictures | PDF | Limits | Tells what a model can see |
|---|---|---|---|---|
| **Anthropic** | `{"type":"image","source":{"type":"base64","media_type","data"}}`. JPEG, PNG, GIF, WebP | The same as `"document"` | Request 128 MB, picture 10 MB as base64, 8,000 points, 100 or 600 pictures, 100 or 600 PDF pages. Bedrock: request 20 MB, picture 5 MB. Google Cloud: 30 MB. Foundry: 32 MB | `capabilities.image_input` and `pdf_input` in the model list |
| **OpenAI, Responses** | `{"type":"input_image","image_url":"data:…","detail"}`. PNG, JPEG, WebP, still GIF | `{"type":"input_file","filename","file_data":"data:…"}` | Request 512 MB, 1,500 pictures. Files under 50 MB, together too. No limit of pages is stated | No |
| **OpenAI, Chat Completions** | `{"type":"image_url","image_url":{"url":"data:…","detail"}}` | `{"type":"file","file":{"filename","file_data"}}`, only PDF | As above. Tool results can only be text | No |
| **Azure OpenAI** | As OpenAI | Responses: as OpenAI. For Chat Completions its page says nothing about files | Picture 20 MB | No |
| **Google, Interactions** | `{"type":"image","data","mime_type"}`. PNG, JPEG, WebP, HEIC, HEIF | `{"type":"document","data","mime_type"}` | Request 100 MB, though the page on pictures still says 20. PDF 50 MB and 1,000 pages | Not found |
| **Ollama** | `"images":["<base64>"]` in `/api/chat`. Through the Chat Completions address that we use: as OpenAI, to try | No | Not written down | `"vision"` in `capabilities` of `/api/show` |
| **OpenRouter and other compatible ones** | As Chat Completions | OpenRouter: as Chat Completions, for every model. Others differ | Differs | OpenRouter: `architecture.input_modalities` |

Pages: Anthropic [vision](https://platform.claude.com/docs/en/build-with-claude/vision), [image sizes](https://platform.claude.com/docs/en/build-with-claude/vision-coordinates), [PDF](https://platform.claude.com/docs/en/build-with-claude/pdf-support), [request sizes](https://platform.claude.com/docs/en/api/overview) and [model list](https://platform.claude.com/docs/en/api/models/list). OpenAI [images](https://developers.openai.com/api/docs/guides/images-vision), [files](https://developers.openai.com/api/docs/guides/file-inputs) and [Chat Completions](https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create). [Azure](https://learn.microsoft.com/en-us/azure/foundry/openai/how-to/gpt-with-vision). Google [images](https://aistudio.google.com/docs/image-understanding), [documents](https://aistudio.google.com/docs/document-processing) and [sending files](https://aistudio.google.com/docs/file-input-methods). Ollama [vision](https://docs.ollama.com/capabilities/vision) and [API](https://raw.githubusercontent.com/ollama/ollama/main/docs/api.md). OpenRouter [models](https://openrouter.ai/docs/guides/overview/models).

- **Always base64 in the request.** The providers' stores for files would keep your files with them, have to be cleaned up, and differ from each other. Addresses would need a public server.
- **Files come before the text** of their message, as Anthropic recommends.
- **Only PNG and JPEG are sent**, which all of them take. So HEIC, GIF and WebP need no rules of their own.
- **Text files** go as text, with their name in front, to every model. They need nothing from the API.

### Models that can't see pictures

`ModelInfo` gets `sees` and `reads_pdf`, each yes, no or unknown. They come from the provider's model list, then from the price list (`modalities` at models.dev), and your own setting for the model goes first.

The price list alone can't say no. It has this for all 10,839 of its models, but it says that `gpt-5.2` takes no PDF, while OpenAI's page says that every model that sees pictures does. So its no counts as unknown.

- **No:** the tile says "This model can't see pictures", and Send is refused with a hint to another model. Nothing is left out silently.
- **Unknown:** it is sent. If the provider refuses it, the error says so and offers **Try without the files**.
- **You switch to such a model later:** earlier pictures become a line such as "[Picture: login.png, 1200 × 800, not shown to you]". A line above the box says how many. Going back to the first model sends them again.

## Protocol

Announced as `attachments`, since `files` is the panel with the project's files. The app shows nothing of this without it.

A message is at most 16 MB of JSON, so files travel in pieces of **1 MB**, as base64. Small pieces also let the events of a running reply through in between.

| Command | Answer |
|---|---|
| `StartAttachment { path, bytes, hash, writer }` | `AttachmentStarted { attachment_id, have, is_secret }`. `have` says from where to go on |
| `AttachmentPiece { attachment_id, at, data }` | `Done`, once it is on the disk |
| `EndAttachment { attachment_id }` | `AttachmentReady { attachment }` after checking size, hash and content, or why not |
| `GetAttachment { thread_id, attachment_id, from }` | `AttachmentData { data, next }`, one piece |
| `DropAttachment { attachment_id }` | `Done`. Only for one that wasn't sent |

`SendMessage`, `EditMessage`, `QueueMessage`, `SendNow` and drafts get `attachments`, a list of IDs.

- **One piece is on its way at a time** for each file. After a lost connection the app asks with the same hash and goes on at `have`. Nothing is sent twice. Only an unfinished file of the same window is found by its hash, so nobody can find out which files a server has.
- **Remote servers** need nothing more: it is the same connection. The tile shows how far it is, and Send waits for it.
- **The app keeps small pictures** in memory, up to 64 MB, and fetches others when they come into view. It never gets a path on the server.

## The rest of the app

| | |
|---|---|
| **Versions** | Each version has its own list. Editing a message starts with its files, and you can take some away or add some. Files of other versions stay |
| **Fork** | The files that the copy needs are copied too, as hard links where the disk can do it. So each thread owns its folder and can be deleted alone |
| **Delete a thread** | First its file, then its folder, as with `calls/`. If that is interrupted, the next start finishes it |
| **Queue** | A queued message keeps its files. Deleting it deletes them |
| **Export** | Markdown and JSON name them: "[Picture: login.png]". A second choice, **with files**, writes a folder with the text and the files in it |
| **Search** | Finds names. The text of a text file counts as well. Not what is in a PDF |
| **Titles** | The model for titles gets the names only, never the files |
| **Reports** | Nothing new: the provider counts them as input |
| **Copy** | Copy on a message copies its text. A picture has its own Copy and Save |
| **Secrets** | A file that usually holds keys, such as `.env`, asks first. The same list as for tools |

## Compacting

The estimate can't know a picture's size from its text, so it needs a number that is safe for all:

- **Picture:** the larger of `⌈w/28⌉ × ⌈h/28⌉` and 1.2 × `⌈w/32⌉ × ⌈h/32⌉`, so at most about 5,200 tokens at 2,000 × 2,000. Models that scale it down take less. A few old OpenAI models count in tiles, and `gpt-4o-mini` counts far more, 25,500 tokens for a square picture and up to 48,200 for a long one. So for it, and for each model that surprises us, the correction from the last request helps only afterwards. The path for "too long" stays the safety net.
- **PDF:** for each page 4,600 tokens: 3,000 for its text and 1,568 for its picture, the largest numbers on Anthropic's page. Google says at most 1,120, so that counts there. OpenAI gives no number. The app says how many pages there are. If it can't, the size counts: a page for each 50 KB, and at least one.
- **The correction** learns from text only. A request with pictures would teach it a wrong ratio, so their estimate is taken away before it is compared.

**The summary:** the writer of the summary gets the pictures if it can see them, otherwise their names. After the mark, pictures from before it are no longer sent, and the summary says what mattered in them. Your newest messages keep theirs. The files themselves stay, so you still see everything.

## What a harness gets

**Built.** Every harness gets the files of a message once, with that message, because it remembers the conversation itself. If a message has to begin a new conversation, as after a restart in the very first reply, its files go once more. In the thread they stay as they are, once. A file that is gone by then is named to the harness, as one that can't be read any more. The limits are those for our own models, and the one for all files counts only those of the message.

The text of the message comes first, so that a command such as `/review` stays at the start. After it come the files in their order. Only for Claude Code the files come first and the text last, because it looks for a command and for `@` only in the last block. Files that the text names with `@` go the same way, see [names in messages](names-in-messages.md#what-is-sent).

- **A text file** goes to all of them as text, in the same words as for a model ("The user attached the file…"). ACP and others have a way of their own for files. But the text itself works everywhere, needs no question about reading outside of the project, and shows the file as it was when it was sent.
- **A picture** goes as a line with its name and size, and then the picture itself:

| Harness | How a picture goes | Where we learn whether it can |
|---|---|---|
| Codex | `turn/start` with an `image` and its address with the data in it | The kinds that `model/list` gives for each model. Tried with the real program |
| OpenCode's own server | `files` with the same kind of address, also with a command | The kinds that each model takes. **Not tried** with the real program |
| ACP | An `image` block | `promptCapabilities.image`, for the whole harness |
| Claude Code | One line of JSON as its input (`--input-format stream-json`), when there are files | Its models all see. Tried with the real program and a pretend model |

- **If the harness or its model can't take pictures**, the message box says so and Send waits. "Can it see pictures" in a model's own settings counts before what the harness says.
- **Before its first message**, an ACP harness may not have said yet what it takes. If it then says no, the message fails as a whole before anything is sent, with the reason. From then on the message box knows.
- **Try again** sends the files again. Going on with a reply that was stopped doesn't.
- An app or server from before this says no to files for a harness, as it did.
- A tool of a harness that returns a picture shows only its text. [Those of MCP servers](mcp.md#answers) show it.

## Safety

- **A file is data from anywhere.** Size and points are checked before anything is decoded, against pictures that are small as a file and huge when opened. Decoding fails with an error and never ends the program.
- The server decodes nothing. It reads the header for the size, and compares it with what the app said.
- The server never opens a PDF. It looks for `%PDF-` at the start and for `/Encrypt`. The app opens it only in the [locked-in helper](files-and-terminal.md#pdf-the-design).
- Text in a picture can try to steer the model. Permissions don't change by that: questions are asked as before.
- `config.json`, logs and reports never hold names or content of files.

## What Blood can and can't do

Read in version 0.0.22. Only reading and writing pictures was tried, on macOS:

| | macOS | Linux |
|---|---|---|
| Read PNG, JPEG, GIF, make smaller, write PNG and JPEG (`image`) | Yes. WebP not tried | Same code, not tried |
| HEIC, the usual format of iPhone photos | Not in Blood. ImageIO of macOS reads it, in our locked-in helper | No |
| Choose files (`ui.desktop.open_files`) | Yes | **No** |
| Paste a picture or files (`clipboard_read_png`, `clipboard_read_files`) | Yes | **No**, only text |
| **Drop files on the window** | **No.** The window library reports no such event | **No** |

- **Dropping can't be built with Blood 0.0.22.** It needs an event in its window library, or our own code against macOS inside its window. The second is a workaround that breaks with the next version. So we'd ask Blood for it, and build paste and choose now.
- **On Linux** none of the three works. There, a path typed or pasted into the box can be offered as a file. It works everywhere, and needs nothing from the system.

## Order

Each can be released by itself.

1. **Text files**, with paths, choosing and pasting. No API changes, but all of the protocol, storage, versions, forks, deleting and export. **Built.**
2. **Pictures:** making them ready, the providers, what models can see, the estimate, the summary. **Built.**
3. **PDF:** the providers, the first page, the text for models that take none. And HEIC on macOS. **Built.**
4. **Harnesses:** text files and pictures for all of them. **Built.**
5. **Dropping**, once Blood has it.

Before 2, someone with keys should send one small picture to each provider that you use.

## Text files as built

- **What the model gets:** `[The user attached the file "notes.txt". Its content follows.]`, the text and `[End of the file "notes.txt"]`, before the words of the message. These words must never change, because threads that have them are sent again ([0011](../decisions/0011-history-only-grows.md)). They are put in just before a request, so the thread's file stays small.
- **`media_type` is text, not a list of kinds,** so that an app from before can read a thread with a kind it doesn't know.
- **`tokens`** is an estimate the server makes once, for compacting.
- **A new file** is in `data/files/new/` until a message, the queue or a draft of a thread names it. Then the thread gets its own, as a hard link or else a copy. So each thread can be deleted alone.
- **Cleaning up** happens after a new file, at most once a day, and only takes what is older than a day and named by nothing. Drafts count, however old they are, and so does what only the server's memory has yet. A file that a draft has just let go stays for one more round, because the message that takes it may still be on its way. **A thread or a list of drafts that can't be read counts as naming everything**, and so does one of which only a copy is left. Nothing of it is deleted.
- **Secrets:** for a file whose name usually means keys, the tile asks before anything of it is sent. Not with "Never asks". The list is the one for tools.
- **The user's computer:** choosing, pasting and a written path mean files of the computer with the app. With a server on another machine, an offered path says "On this computer".
- **Send waits** for files that are on their way, and says what stands in its way.
- **A message can have only files.** Its title then comes from their names.
- **Harnesses** get them too, see [what a harness gets](#what-a-harness-gets).
- **A queued message** keeps its files. Its text can be changed, its files can't.
- **An export** names files. One with the files in a folder isn't built.

## Pictures as built

**On the way in**

- PNG, JPEG, GIF and WebP are read, and PNG or JPEG is sent. Of a moving GIF it is the first picture.
- **HEIC**, on macOS only: the system reads it in the locked-in helper that also draws PDFs, already turned and at most as large as it is needed, and the app writes it as JPEG. That lock is a little wider than for a PDF, because the system decodes HEIC in a process of its own. On Linux the tile says that it can't be read, and a message says to save it as JPEG first.
- The desktop program decodes, turns, makes smaller and writes anew in a task of its own, one picture at a time, with the same helper that shows pictures in the files panel (`packages/desktop/pictures.blood`). The `app` package only says which side is allowed.
- **"Keep the original size"** still has the providers' limits. A picture above 7 MB or 8,000 points is made smaller in steps to 70% until it fits, and the tile says "made smaller".
- A copied picture without a file, such as a part of the screen, is pasted as "Pasted picture.png". If the clipboard has text too, the text is pasted.
- A file of the files panel goes with the message when it is dragged onto the conversation or by "Add to message" in its menu. The app reads it from this computer, so with a server on another machine, with a harness, and for a folder, only its name goes into the text (a harness reads the file there itself). A file that was copied with ⌘C in the panel isn't on the clipboard of the computer, so it can only be pasted in the panel.

- **Memory**, measured in a release build with the largest that is allowed (a JPEG of 6,720 × 4,480 points and 20 MB, turned): 75 MB at 2,000 points, and 147 MB with "Keep the original size". A usual photo of 12 million points takes 55 to 83 MB. macOS takes some of it back only later, so several of the largest in a row at their own size reach 180 to 200 MB, and that doesn't grow further. It takes 0.1 to 1 second, and up to 3 when a large one is turned at its own size.
- When a large JPEG and its smaller copy don't fit in memory together, half the size is taken, even if that is less than asked for. A PNG like that is refused as too large.

**What a model gets**

- Pictures first, then the words. The server reads them from the disk for each request, so a thread's file stays small.
- **Whether a model sees** comes from your setting for the model, then from the provider's list, then from the price list, which can only say yes. "No" refuses new pictures, and earlier ones become a line with their name. "Unknown" sends them. If the provider refuses, the reply offers **Try without the pictures**, which sets the model to "No".
- **Limits of a provider** are checked before sending: 128 MB for Anthropic, 30 MB for Claude at Google Cloud, 32 MB at Azure, 100 MB for Google, 100 or 600 pictures, and no side over 3,000 points with more than 20. The limit for all files of a conversation is lower by default and comes first.
- **The estimate** counts 28-point squares, and learns its correction only from requests that are mostly text.
- **The summary** gets the pictures only with the setting for it, only if its model sees, and at most 20 pictures or 12 MB in one request. If the provider refuses them, it is asked again without.

**In the window**

- A picture has its place before it is there, so nothing moves. Only those in view are fetched, one at a time.
- The app keeps up to 40 small copies and 32 MB of files. The rest is fetched again.
- A click shows it large, with **Save as…**, and **Copy** for a PNG. The clipboard of `ui.desktop` takes only PNG.
- On Linux only a written path adds a picture, since `ui.desktop` can't choose or paste files there.

## PDFs as built

**On the way in**

- The app asks the locked-in helper how many pages a PDF has and how large the first is. One with a password, or a damaged one, is refused at once. If nothing here can look (Linux without `pdftoppm` and `bwrap`), it is sent without the number, and the tile shows none.
- **The first page** is the picture of the PDF in the tile and in the message. A click shows it large, with **Save as…** for the whole file. With a server on another machine, a PDF over 8 MB is fetched only when you click.

**What a model gets**

- The PDF itself, in the form of each API above, before the words. A line in front says its name and pages. Nothing is uploaded to a provider's store.
- **Whether a model takes PDFs** comes from your setting for the model, then from the provider's list, then from what is known of the API: an OpenAI model takes them if it sees pictures, and Ollama takes none. The price list can only say yes. "Unknown" sends it, and if the provider refuses, the reply offers **Try without the PDFs**, which sets the model to "No".
- **For a model that takes none**, Send is refused with the reason, and the tile offers **Use text**. Then the text goes as a text file in place of the PDF, with the limit for text files. It says at its start that pictures and layout are missing, and names each page whose text can't be read: an empty one, or one where over 1 in 20 characters is no real letter, which happens when a PDF doesn't say which letters its signs are. You are told how many. If no page has text, as in a scan, the app says so and sends nothing. We read no text out of pictures.
- **Limits checked before sending:** for Anthropic no PDF with a password, and at most 600 pages and pictures together, or 100 if the model takes less than 1 million tokens. Google: 1,000 pages for each PDF. OpenAI: below 50 MB together. The limit for all files of a conversation (20 MB) usually comes first, so a PDF above that needs both settings.
- **The summary** gets the name and the pages of a PDF, never the PDF. The search doesn't look into PDFs.

**Know this about OpenRouter:** for a model that doesn't take PDFs itself, OpenRouter reads the PDF with a service of its own, by default for $2 per 1,000 pages. Its list says which models do, and our "Ask the provider" goes by that. Only your own "Yes" for such a model can lead to that charge.

**Not built, or not tried:** no real provider has got a PDF from us. The text on Linux was tried only with a stand-in for `pdftotext`. Harnesses get no PDFs: Send is refused, and **Use text** is offered as for a model that takes none. The number of pages is the word of the app, since the server doesn't open the file.

## Questions

Until you answer, these count:

1. **Start without dropping.** Paste, a button and a written path work. No own code against macOS: we ask Blood for the event.
2. **Pictures are made smaller, to 2,000 points,** with "Keep the original size" as a choice, within the provider's limits. The tile says when one was made smaller.
3. **Pictures go to the model that writes summaries only if it can see them and a setting says so.** The setting is off at first, because it costs. Without it, the summary has their names and what was said about them.
