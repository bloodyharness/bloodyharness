# 0011: Only ever add to a conversation

Status: accepted by the lead, 2026-12-25. The user asked for tools next, and tools need this

**Proposal.** What was sent to a provider stays exactly as it was. We store what was really sent, shorten tool output before sending it the first time, and put news at the end. Reasoning goes back only for the latest unbroken run of replies made with the same account, model, system prompt and tools.

**Why.** Anthropic refuses requests whose earlier history changed, and OpenAI can drop the reasoning. See [tool calls](../reference/provider-tool-calls.md#changing-earlier-history-breaks-it). One rule for all providers is simpler than one each. It also keeps provider caches useful.

**Cost.** After switching models, the new model doesn't get the old one's reasoning, even where it could read it. Long threads can't be trimmed quietly. They are [compacted](../phases/compacting.md) instead: a visible mark with a summary begins a new history.
