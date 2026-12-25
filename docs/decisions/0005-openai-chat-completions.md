# 0005: Use OpenAI's Chat Completions API

Status: rejected, 2026-12-25. We use current APIs instead: [0009](0009-current-provider-apis.md).

**Proposal.** Use Chat Completions for OpenAI in phase 1, not the newer Responses API.

**Why.** Ollama and most custom endpoints speak it too, so one adapter covers three provider types.

**Cost.** Some newer OpenAI features may only be in Responses. Revisit when we add tools.
