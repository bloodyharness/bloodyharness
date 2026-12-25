# 0012: Reach other machines only with the system's SSH

Status: proposed, 2026-12-25

**Proposal.** Run the installed `ssh` program with the user's own config. Never ask for or store SSH passwords, never answer a host key question, and never turn that check off.

**Why.** It already handles keys, agents, jumps and company setups. We would have to write and secure all of that ourselves.

**Cost.** Logins that ask something must be set up in a terminal first. The error must say how.

Details: [phase 2](../phases/phase-2.md).
