# Public release

Status: 0.1.0 was published on GitHub on 2026-12-29, and 0.2.0 is being prepared. Nothing is in a store yet. Store rules were read on 2026-12-28.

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

1. **TLS: done** on 2026-12-28. Encrypted requests go through [the system's `curl`](../decisions/0014-system-curl.md), and Blood's own TLS is out of the server.
2. **The fault in Codex** where old text began the next reply: repaired on 2026-12-31. What comes before the new turn has a name is left out.
3. **Look for keys in the whole history** with a tool made for it, such as `gitleaks`. A search for the usual shapes found none on 2026-12-28, and again on 2026-12-31 in all branches: only the first lines of pretended SSH keys in tests.
4. **Files that visitors expect:** `SECURITY.md`, `CONTRIBUTING.md`, `CHANGELOG.md` and forms for issues were written on 2026-12-31. The user has to switch on **Settings > Security > Private vulnerability reporting** in the repository, or the link in `SECURITY.md` leads nowhere. The pictures in the README are in `docs/pictures/` and come from `scripts/gallery.sh`, which only knows pretended data.
5. **Try the downloads** on a Mac and an Arch system that have never seen the app.

## Downloads on GitHub

Status: written on 2026-12-28. `install.sh` was tried on a Mac with a real app, and its part for Linux with a stand-in. The first run of the workflow stopped at `blood check`: a new machine has none of the packages of `package.lock`. `scripts/install-blood.sh` downloads them now. With that, all steps of the Mac's job worked on a Mac with an empty home folder. The second run stopped at two tests that only knew macOS 26, while GitHub has macOS 15; nothing was wrong in the app. The tests are now a job of their own, so that they don't hide whether the builds work. **The job for Linux has never run.**

**To release a version:**

1. Write it into `RELEASE` in `packages/protocol/types.blood`, into each `package.blood` and into `CHANGELOG.md`, run `scripts/check.sh` and merge.
2. Push the tag: `git tag v0.2.0`, then push it to `bloodyharness/bloodyharness`, where the workflow makes the draft.
3. [The workflow](../../.github/workflows/release.yml) builds everything and makes a **draft**. Nobody else sees it yet.
4. Try the files, write what is new, and publish it as a **pre-release**. Try a remote machine with it, then take the mark away. Only then does the command in the README give the new version.

To try the workflow without a release, start it by hand on GitHub, under **Actions > Release > Run workflow**. GitHub shows that button once the file is on the main branch.

`scripts/release.sh` makes these files, and `install.sh` and `uninstall.sh` lie beside them:

| File | For |
|---|---|
| `BloodyHarness-macos-arm64.zip` | macOS 15 or newer, Apple silicon |
| `bloodyharness-linux-x86_64.tar.gz` | Any Linux with `curl`, and the AUR |
| `bloodyharness-linux-x86_64.deb` (later) | Ubuntu and Debian, once somebody has tried it there |
| `bloodyharness-server-SYSTEM`, four of them | The app gets them itself, for remote machines and containers |
| `SHA256SUMS` | Checking the others |

- **Links that never change.** The names have no version in them, so `https://github.com/bloodyharness/bloodyharness/releases/latest/download/NAME` always gives the newest. A website or the README can point there.
- **Normal releases, `0.1.0` and so on.** GitHub leaves out what is marked as a pre-release when it looks for the latest. "Early release" goes into the text instead.
- **A release for each version, not for each commit.** Then every bug report names a version, and the AUR has something fixed to point at.
- **The version** is written in the packages and in `protocol.RELEASE`, and the script checks that `RELEASE` agrees with the tag.
- **Linux is built on Ubuntu 24.04,** because a program built on Arch may not start where the C library is older. Ubuntu 22.04 and Debian 12 are older, so the app isn't expected to start there.
- **`uninstall.sh`** removes only what `install.sh` made, and stops the server of that copy only. It never deletes `~/.bloodyharness`, which has the keys and threads, and which another copy may use. It says how to do that instead. Tried on Linux with a stand-in, and not on a Mac yet.
- **`scripts/install-dev.sh`** installs what is in a checkout, through `install.sh` with a folder instead of GitHub. So there is one place that knows where things go. It also builds the servers for other machines. Not tried on a Mac yet.
- **Licences** of Blood and `wgpu-native` come along with ours.
- **The menu entry on Linux** has `FOLDER` in it, which `install.sh` and packages replace.
- **The apps have no servers for other machines in them,** only the list. They [download the one that is needed](../architecture/client-server.md#programs-for-other-machines) from their own release. Nobody can download from a draft, so installing on a remote machine can only be tried after publishing: publish as a **pre-release** first, which the links to the latest leave out, try it, and then take that mark away.

## macOS without an Apple account

The app is signed "ad hoc", which costs nothing. What that means:

- **`install.sh` has no extra step,** because macOS marks only what a browser and the like have downloaded.
- **macOS stops the first start** of an app that a browser downloaded. The user opens it once, then goes to **System Settings > Privacy & Security** and clicks **Open Anyway** ([Apple's page](https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unidentified-developer-mh40616/mac)). The release page and the README have to show this with a picture, before the download.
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

1. The fault in Codex
2. The user creates the repository. History scan, `SECURITY.md` and the other files, pictures
3. The first run of the workflow. `check.yml` checks every change on Linux: written on 2026-12-31, and not run on GitHub yet
4. `0.1.0` on GitHub, then the AUR package that points to it
5. Reports from Ubuntu, `.deb`, then Snap

The app doesn't look for its own new versions yet. A line in Settings with a link comes next, and can be switched off.
