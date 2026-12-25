# 0003: Keep API keys in a private file

Status: accepted, 2026-12-25

**Decision.** Store keys in `.bloodyharness/secrets.json`, readable only by the user (`0600`), on both platforms. Allow environment variables instead.

**Why.** It fits files-only storage and works on a remote server with no desktop. Blood's credential package supports only the macOS Keychain, not Linux.

**Cost.** The file isn't encrypted, so any program running as you can read it. The Settings screen must say so.

**Alternative.** Use the Keychain on macOS and a file on Linux. Safer on a Mac, but there are two paths to maintain. It can be added later behind the same interface.
