# 0008: Exchange lines of JSON over any byte stream

Status: proposed. Replaces the HTTP and SSE part of [0006](0006-separate-server-program.md).

**Proposal.** The client and server exchange JSON-RPC messages, one per line, on a single two-way stream. Locally that is a Unix socket. Remotely it is SSH running `bloodyharness-server connect`.

**Why.** We need to reach servers through several machines in a row. One plain stream passes through any chain of SSH commands, and HTTP would need several connections or a tunnel. It is also smaller, and simple to use from any SDK.

**Cost.** We handle message limits, slow clients and reconnecting ourselves. Browsers and ordinary HTTP tools can't connect directly.

Details: [client and server](../architecture/client-server.md).
