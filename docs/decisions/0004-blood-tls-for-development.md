# 0004: Use Blood's TLS for development

Status: replaced by [0014](0014-system-curl.md) on 2026-12-28

**Decision.** Use Blood's own TLS during phase 1, for development only and with low-limit API keys. Decide again before any public release.

**Why.** It is what Blood's `http` package provides, and it connected to the providers we tried. See [Blood capabilities](../reference/blood-capabilities.md).

**Cost.** Blood's docs call it pre-alpha, unaudited and not for production. API keys and chats travel over it.

**Alternative.** Connect through a system TLS library. More work, so all network code stays in one place to keep this possible.
