# Decisions

One short file per choice: what we decided, why, and what it costs. To reverse one, add a new file and mark the old one replaced.

| # | Decision | Status |
|---|---|---|
| [0001](0001-files-only-storage.md) | Store everything in plain files | Accepted |
| [0002](0002-client-server-split.md) | Split client and server from phase 1 | Replaced by 0006 |
| [0003](0003-api-keys-in-a-file.md) | Keep API keys in a private file | Accepted |
| [0004](0004-blood-tls-for-development.md) | Use Blood's TLS for development | Replaced by 0014 |
| [0005](0005-openai-chat-completions.md) | Use OpenAI's Chat Completions API | Rejected, see 0009 |
| [0006](0006-separate-server-program.md) | Make the server a separate headless program | Accepted |
| [0007](0007-server-lifecycle.md) | Start the server on demand, stop it when idle | Accepted |
| [0008](0008-json-lines-over-any-stream.md) | One message format over several kinds of connection | Accepted |
| [0009](0009-current-provider-apis.md) | Use each provider's current API | Accepted |
| [0010](0010-messages-as-parts.md) | Store a message as a list of parts | Accepted |
| [0011](0011-history-only-grows.md) | Only ever add to a conversation | Accepted |
| [0012](0012-system-ssh.md) | Reach other machines only with the system's SSH | Proposed |
| [0013](0013-tool-permissions.md) | Tool permissions are configurable, and ask by default | Accepted |
| [0014](0014-system-curl.md) | Make encrypted requests with the system's curl | Accepted |
| [0015](0015-persistent-agent-tools-for-harnesses.md) | Give persistent agents on a harness our tools through an MCP server of our own | Accepted |
