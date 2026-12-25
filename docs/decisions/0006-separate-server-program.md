# 0006: Make the server a separate headless program

Status: accepted, 2026-12-25. Replaces [0002](0002-client-server-split.md). The HTTP and SSE part is replaced by [0008](0008-json-lines-over-any-stream.md).

**Decision.** `bloodyharness-server` is its own small program from phase 1. The app is one client of it. They talk with HTTP and SSE over a Unix socket.

**Why.** Work continues when the app closes or switches threads. The same program can later run on remote machines and inside SDKs. Using a real connection from day one means the split is always tested.

**Cost.** Phase 1 now includes starting, stopping, reconnecting and version checks. We also ship and update two programs.

Details: [client and server](../architecture/client-server.md).
