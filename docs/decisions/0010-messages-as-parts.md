# 0010: Store a message as a list of parts

Status: accepted by the lead, 2026-12-25. The user asked for tools next, and tools need this

**Proposal.** Replace `Message.text` with `Message.parts`: an ordered list of text and reasoning now, and tool calls and results in phase 3. A part can carry data that only its provider's adapter reads.

**Why.** A reply with tools is text, call, result, more text, in that order. Providers also need their sealed reasoning back in the same place. One text field can't hold that. The types are used by five packages, so changing them later costs more than now.

**Cost.** A change to `protocol`, `store`, `server`, `providers` and `app` in the middle of phase 1. Old thread files must still load.

**Alternative.** Keep `text` and add a separate list of tool calls. It is smaller, but loses the order.

Details: [phase 3](../phases/phase-3.md#change-now).
