# Public release

Status: being prepared, 2026-12-28. Nothing is published. Store rules were read on 2026-12-28.

## Decided by the user

On 2026-12-28:

- **Licence:** MIT.
- **Repository:** `github.com/bloodyharness/bloodyharness`. The user creates it.
- **History:** stays, with the author's address in the commits. We don't write that address anywhere else.
- **App's identifier:** `io.github.bloodyharness`.
- **Only free ways to publish.** So no Apple developer account, no notarized app and no Mac App Store.
- **Where people get it:** GitHub for macOS and Linux, and stores for Linux, with the AUR for Arch and what builds on it.
- **Systems:** macOS and Linux. Blood's `ui` has experimental support for Windows, and our own code expects Unix, so Windows isn't planned.

## What is tested

The user has tried it by hand on macOS and Arch Linux: chat, harnesses, remote machines, containers, containers on remote machines, files and terminals. All of it worked, and unknown bugs are to be expected. The boxes in [testing by hand](../testing-by-hand.md) weren't ticked one by one, so they don't show this.

## Before the first release

1. **Decide about TLS.** Keys and chats travel over [Blood's TLS](../decisions/0004-blood-tls-for-development.md), and Blood's guide says not to use it in production. Proposed: a trial with the system's `curl`, as we already use [the system's SSH](../decisions/0012-system-ssh.md). Keys would go in through standard input, never in arguments. The trial has to show streaming without delay, Stop at once and ten threads together. **If we release before that, the README has to keep saying it.**
2. **Repair the known fault in Codex** where old text begins the next reply ([open problems](../next.md#open-problems)).
3. **Look for keys in the whole history** with a tool made for it, such as `gitleaks`. A search for the usual shapes found none on 2026-12-28.
4. **Files that visitors expect:** `SECURITY.md` with a private way to report, `CONTRIBUTING.md`, `CHANGELOG.md`, forms for issues, and pictures of the app in the README, taken with `--demo` so that nothing private shows.
5. **Try the downloads** on a Mac and an Arch system that have never seen the app.

## Downloads on GitHub

`scripts/release.sh`, to be written, makes these from a tag:

| File | For |
|---|---|
| `BloodyHarness-macos-arm64.zip` | macOS 15 or newer, Apple silicon |
| `bloodyharness-linux-x86_64.tar.gz` | Any Linux, and the AUR |
| `bloodyharness-linux-x86_64.deb` | Ubuntu and Debian, once somebody has tried it there |
| `SHA256SUMS` | Checking the others |

- **Links that never change.** The names have no version in them, so `https://github.com/bloodyharness/bloodyharness/releases/latest/download/NAME` always gives the newest. A website or the README can point there.
- **Normal releases, `0.1.0` and so on.** GitHub leaves out what is marked as a pre-release when it looks for the latest. "Early release" goes into the text instead.
- **A release for each version, not for each commit.** Then every bug report names a version, and the AUR has something fixed to point at.
- **The version** is written in the packages and in `protocol.RELEASE`, so the script checks that they agree with the tag.
- **Linux is built on an older system,** such as Ubuntu 22.04 or 24.04 on GitHub's machines, because a program built on Arch may not start where the C library is older.
- **Licences** of Blood and `wgpu-native` come along. `scripts/build-app.sh` copies ours and Blood's, and the one of `wgpu-native` is still missing.
- **The menu entry on Linux** names the folder it was built in. A package needs fixed paths.

## macOS without an Apple account

The app is signed "ad hoc", which costs nothing. What that means:

- **macOS stops the first start** of a downloaded app. The user opens it once, then goes to **System Settings > Privacy & Security** and clicks **Open Anyway** ([Apple's page](https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unidentified-developer-mh40616/mac)). The release page and the README have to show this with a picture, before the download.
- **Building it yourself** has no such step.
- **After an update macOS may ask again** for folders and the keychain, since it can't see that the new app comes from the same people. To try: a certificate we make ourselves may keep that stable, also for free.
- **[Homebrew's own list](https://docs.brew.sh/Acceptable-Casks) is closed to us,** because apps there must pass Apple's check. A tap of our own is possible, but doesn't remove the step above.

## Linux stores

| Store | When | What it needs |
|---|---|---|
| **AUR** | With the first release | `bloodyharness-bin`, which installs the archive from GitHub. The suffix is the AUR's rule for programs that come already built. Later perhaps `bloodyharness`, which builds from source, once Blood can be installed as a package. The user needs a free account there. Manjaro, EndeavourOS, CachyOS and others can use it too |
| **Snap Store** | After the first reports from Ubuntu | A free account and "classic" confinement, since we start the user's own tools. That is [asked for in the forum and reviewed by hand](https://snapcraft.io/docs/reference/administration/reviewing-classic-confinement-snaps/) |
| **Flathub** | Perhaps, much later | See below |

**[Flathub's rules](https://docs.flathub.org/docs/for-app-authors/requirements)** are hard for us. Everything is built from source without network, which may include Blood's compiler. Code written with AI must be disclosed, and may be refused. The manifest and the request must be made by a person without AI. Permissions must be minimal, while we need the user's files and programs. It would also want a longer identifier there, with four parts.

## Order

1. TLS and the fault in Codex
2. The user creates the repository. History scan, `SECURITY.md` and the other files, pictures
3. `scripts/release.sh`, and GitHub Actions that check every change and build for Linux
4. `0.1.0` on GitHub, then the AUR package that points to it
5. Reports from Ubuntu, `.deb`, then Snap

The app doesn't look for its own new versions yet. A line in Settings with a link comes next, and can be switched off.
