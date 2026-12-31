# Changes

What people notice, newest first. Each version is a [release on GitHub](https://github.com/bloodyharness/bloodyharness/releases).

## 0.2.0, not released yet

- **Persistent agents** that keep their own folder, notes and instructions. They can suggest work to each other and to your projects, and you pass each piece on with a click.
- **Subagents** of Claude Code, Codex and OpenCode have cards of their own, which show what they do. You can write to them while they work.
- **Work in the background:** what Claude Code still runs after its reply is named in a bar and can be ended there. What it says by itself is kept.
- **Queued messages** go on by themselves beside such work, and the queue says why when it can't.
- **Machines:** an address can have a port, such as `user@host:2222`. A machine can download its server itself, and one that isn't connected takes a single line in the sidebar.
- **Settings are found in the palette**, by their name or by words that people would try.
- **Text:** a right-click menu in every field, and selecting, moving and undoing in the message box work as elsewhere on your system.
- **The sidebar and replies** show more: a dot tells the state of each thread, and the line below a reply names the running tool.
- **Linux:** files are chosen with zenity or kdialog, and Nepali, Chinese and other scripts are drawn with the fonts you have installed.
- **A script that removes the app**, `uninstall.sh`, and leaves your threads, settings and keys.
- **Repaired:** old text of Codex no longer begins the next reply, subagents of Claude Code are no longer stopped 10 minutes after its last word, and a terminal that was just closed no longer counts towards the limit.
- **To build it yourself** you now need Blood 0.0.28. On Linux, Clang may be in your own folder.

## 0.1.0, 2026-12-29

The first release, for macOS and Linux.

- **Chat** with OpenAI, Anthropic, Google, Ollama and any compatible server, in many threads at once. Replies carry on when the window is closed.
- **Coding agents:** Claude Code, Codex, OpenCode and others that speak the Agent Client Protocol, with your own logins.
- **Projects:** models read, edit and run things in your folders, and ask first. Changes, files and terminals are beside the conversation.
- **Machines:** servers over SSH, and Docker or Podman containers, in one list with this computer. The app puts its server there when you say yes.
- **MCP servers**, saved prompts, themes, fonts, search, reports of use, and an archive.
