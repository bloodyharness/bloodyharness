# 0008: One message format over several kinds of connection

Status: accepted, 2026-12-25. Replaces the HTTP and SSE part of [0006](0006-separate-server-program.md).

**Decision.** Clients and the server exchange the same JSON-RPC messages however they are connected:

| Connection | For | When |
|---|---|---|
| Unix socket | Same machine | Phase 1 |
| `bloodyharness-server connect` over SSH | Remote machines, through any number of hops | Works from phase 1, app screens in phase 2 |
| WebSocket, through a separate gateway | Browsers | Phase 3 |

On sockets and SSH, each message is one line. On a WebSocket, each is one text message.

**Why.** We want all of these without designing the protocol twice. One two-way stream passes through any chain of SSH commands, which HTTP with SSE does not do easily. Keeping web code in a separate gateway keeps the main server small and off the network.

**Cost.** We handle message limits, slow clients and reconnecting ourselves. Browser users run one more program.

Details: [client and server](../architecture/client-server.md).
