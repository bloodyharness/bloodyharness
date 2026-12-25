# 0010: Build and test on the Mac first

Status: proposed

**Proposal.** All phase 1 work and automatic tests run on the Mac. Linux gets its own milestone at the end of phase 1, using a Linux virtual machine on the same Mac. No second computer is needed.

- **Server tests** need only a small Linux system without a screen.
- **App tests** need a Linux desktop in the virtual machine, with graphics support.
- If the project moves to GitHub, its hosted Linux machines can run the server tests automatically.

**Why.** The Mac is the machine we have, and nothing for running Linux is installed on it yet. The server on Linux matters most, because most cloud machines run it.

**Cost.** Linux problems show up later. To limit that, avoid Mac-only features in the server.
