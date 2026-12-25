# 0009: Use each provider's current API

Status: accepted, 2026-12-25. Replaces the proposal in [0005](0005-openai-chat-completions.md).

**Decision.** Use OpenAI Responses, Google Interactions and Anthropic Messages. Use Responses for Ollama and custom servers too, with Chat Completions as a fallback for custom servers.

**Why.**

- OpenAI [recommends Responses for streaming](https://developers.openai.com/api/docs/guides/streaming-responses).
- Google made Interactions [generally available in June 2026](https://ai.google.dev/gemini-api/docs/interactions/interactions-overview) and [recommends it for new work](https://ai.google.dev/gemini-api/docs/migrate-to-interactions).
- Ollama [supports Responses](https://docs.ollama.com/api/openai-compatibility) since 0.13.3.

**Cost.** Four adapters, not three. Newer APIs may change more.
