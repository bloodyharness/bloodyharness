# 0012: Reach other machines only with the system's SSH

Status: proposed, 2026-12-25. Changed on 2026-12-26: the app may ask for passwords, and a server can have a key file. That is written, but not tested yet, and the keychain is missing.

**Proposal.** Run the installed `ssh` program with the user's own config. When `ssh` needs an answer, such as a password, a passphrase or a code, the app shows its question and passes the answer on. Never turn off the check of host keys.

**Why.** `ssh` already handles keys, agents, jumps and company setups. We would have to write and secure all of that ourselves. At first the app never asked, so machines with a password had to be set up in a terminal. The user asked to change that.

**What stays.** Keys and agents come first. A machine that needs no answer works as before. A changed host key is refused, with no way around it in the app.

**Three kinds of machines.** Some work through the user's SSH config or agent, some want a certain key file such as a `.pem`, and some want a password. The user doesn't have to know which it is: the test finds out and asks for what is missing. Of a key file we save only the path.

**New machines.** The app shows the fingerprint from `ssh` and asks, with "no" as the default. Otherwise a first connection would still need a terminal.

**Passwords.** They are kept only in the app's memory, until it closes. The user can choose to keep one in the system's keychain. They are never in our files, arguments, variables, logs or errors.

**Cost.**

- The app handles passwords now, so a mistake of ours can leak one.
- We depend on the words of `ssh` to know what it asks.
- One-time codes are asked for at every connection.

Details: [phase 2](../phases/phase-2.md#when-ssh-needs-an-answer).
