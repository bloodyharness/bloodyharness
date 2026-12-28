# 0014: Make encrypted requests with the system's curl

Status: accepted, 2026-12-28. Replaces [0004](0004-blood-tls-for-development.md).

**Decision.** Every request to an `https://` address goes through the installed `curl`: providers, MCP servers behind an address, prices and the look for new versions. Blood's own TLS is no longer part of the server. Plain `http://`, such as to Ollama or OpenCode on this computer, stays with Blood's `http` package, which needs no encryption. All of it is in `packages/fetch`.

**Why.** Blood's guide calls its TLS early and unaudited, and says not to use it in production. API keys and chats of other people would travel over it. `curl` is on every Mac and most Linux systems, is updated with the system, and knows the system's certificates and the proxy in `HTTPS_PROXY`. We did the same with [SSH](0012-system-ssh.md).

**How a key stays private.** `curl` gets the address, the headers and the body through its input. So a key is never in an argument, where every program could read it, nor in a file. A test looks for it in the list of all processes. The body has a way of its own, since `curl` takes at most 10 MB as one of its settings, and PDFs are larger.

**What we hold it to.** Only `https`, TLS 1.2 or newer, certificates always checked, redirects never followed, and nothing from the user's `.curlrc`. A value that could begin another setting is refused.

**What it brought,** measured on 2026-12-28 on an Apple processor: after requests to OpenAI, Anthropic and Google the server has 4 MB of memory instead of 18 MB, and its program is 480 KB smaller. All three answered a made-up key as they should. A reply with a real key, and Linux, are still to be tried with it.

**Cost.**

- A process for each request: about 20 ms and 5 MB while it runs, measured on an Apple processor. Text arrives less than 1 ms later than without it.
- A machine without `curl` can't reach a provider, and says so. Small containers often have none. This only counts where our own models run: harnesses make their own connections.
- If our server is killed by force, a `curl` that waits for a reply stays until the next text arrives or the provider closes.

**Alternative.** Link a TLS library into the server. No extra process and no dependency, but it needs a build for each system, room in the 10 MB limit, and an update from us for every hole that is found in it.
