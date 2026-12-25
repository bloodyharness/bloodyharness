# 0002: Split client and server from phase 1

Status: replaced by [0006](0006-separate-server-program.md) on 2026-12-25. The split stays, but the two halves are now separate programs from the start.

**Decision.** The app talks to a server through one interface. In phase 1 both run in the same process. Network connections come later.

**Why.** We want to use remote machines, and later run tools where the project files are. Separating the two after the UI has grown around local files would mean a rewrite.

**Cost.** Some extra structure in phase 1. We keep that small by not building any networking between the two yet.

Details: [client and server](../architecture/client-server.md).
