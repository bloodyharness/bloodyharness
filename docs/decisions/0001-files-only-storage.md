# 0001: Store everything in plain files

Status: accepted, 2026-12-25

**Decision.** No database or cache server. Data is stored as files, in `.bloodyharness/data` under the project root in development and under the home folder in production. An environment variable or a setting can change that.

**Why.** Nothing to install or run, easy to inspect and back up, and it works the same on a remote machine.

**Cost.** We handle locking, atomic writes and file upgrades ourselves, and search will have to scan files or keep its own index file.

Details: [storage](../architecture/storage.md).
