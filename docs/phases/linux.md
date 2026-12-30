# Linux

Status: 2026-12-28. The user has run the app on Arch Linux, with chat, harnesses, remote machines, containers, files and terminals, and it worked. Ubuntu wasn't tried. The table is from the day before. It says for each part how we knew then, and wasn't gone through again line by line. The page also says [what a sandbox for commands would need](#a-sandbox-for-commands-a-plan). Ubuntu 24.04 with GNOME is meant where nothing else is said.

## What we know

**Test**: a test runs the same code, on a Mac. **Reading**: we read our code and Blood's, and nothing ran. **Unknown**: only a Linux machine can tell. When this was written, no row had been tested on Linux itself.

| Part | How we know | What to expect |
|---|---|---|
| **Building the app** | Test of the script with stand-ins, library looked into | `scripts/app-on-linux.sh` says what is missing, then builds. Without it, Blood builds an app that can't open a window. Ubuntu 24.04's own Clang is 18, too old, and `clang-19` is a package of its own |
| Our C code for Linux | Compiled for x86-64 and ARM, not run | No errors or warnings |
| **Opening a window** | Reading | It needs a Vulkan driver, also in a virtual machine |
| **Title bar on GNOME** | Test of the choice, reading | GNOME 46, 50 and today's source don't draw one with Wayland, and `ui` doesn't either, so nobody could move or close the window with the mouse. On GNOME the app takes X11 now, where GNOME draws it. `BLOODYHARNESS_WAYLAND=1` goes back |
| Sharpness | Reading | With X11, `ui` knows no scale. On a screen at 200% the text is small or blurred |
| Title bar on KDE and others | Reading | The desktop draws it |
| Typing accents, dead keys | Reading | Works through xkbcommon |
| Chinese, Japanese, Korean, Nepali input | Reading | None with Wayland, and with X11 not seen either |
| Copy and paste of text | Reading | Works |
| **Pasting pictures or files** | Reading | Doesn't work. A written path adds a file |
| **Button that adds a file** | Test | Hidden, because `ui` can't choose files on Linux. Planned: our own folder list, item 7 of the [first look](first-look.md) |
| Choosing an SSH key | Reading | The dialog doesn't open. The path can be typed |
| **Links** | Test with a stand-in for `xdg-open` | A click opens the browser now. Before, it copied the address. Without `xdg-open` it still does |
| Showing a folder | Test with a stand-in | `xdg-open` opens the file manager. A file shows its folder |
| Editor | Test with a stand-in | Has to be chosen in Settings first |
| Saving a file | Reading | Goes to `~/Downloads`, also where the desktop has another name for that folder |
| **Notifications** | Reading | None. Settings says so |
| Dark mode | Reading | Asks the desktop portal, as GNOME and KDE have it |
| Fonts | Reading | Listed through Fontconfig. What a font lacks comes from DejaVu Sans or Noto Sans only |
| Our icons | Test | Drawn by us, so the same everywhere |
| Screen reader | Reading | None |
| **Keys in the keyring** | Test with a stand-in for `secret-tool` | Needs `libsecret-tools` and a keyring that is open |
| **`PATH`, started from the menu** | Test of the choice | The app asks the user's shell now, as on a Mac. Before, it had only the usual folders |
| Shell for commands | Test on a Mac, reading | `/bin/sh`, which is `dash` on Ubuntu, so a command with `[[` fails there. Our own scripts have nothing that `dash` lacks. Terminals take your `SHELL` |
| Ending commands and what they started | Reading for `/proc` | [Known gaps](../next.md) |
| Terminals | Test on Arch | The same as on a Mac |
| Watching files | Test on a Mac | We look again from time to time and don't use inotify, so it has no limit to run into |
| Exchanging a file while saving | Compiled | Uses `renameat2`. A disk that lacks it takes the slower way |
| Socket | Test | In our folder, or in `/tmp` if that path is too long |
| Server for Linux | Builds | Static, so it needs no library. `scripts/test-on-linux.sh` tests it there |
| Goes on after a logout | Test with a stand-in for `loginctl` | Unknown on a real machine |
| **Pages of PDFs** | Test with stand-ins | Needs `poppler-utils` and `bubblewrap`. On Ubuntu 24.04 Bubblewrap isn't allowed to work at first, see [below](#what-each-needs-on-ubuntu), and the app says so |
| HEIC photos | Test | Refused, with a sentence |
| **Sandbox for commands** | Test | None. The server refuses the setting, and the app says so |

**Look at these first:** whether a window opens, its title bar, the menu entry, a link, and a command that needs your `PATH`. The steps are in [testing by hand](../testing-by-hand.md#on-linux).

**Repaired while reading:** links, the title bar on GNOME, `PATH` when started from the menu, and the script that builds the app.

**Tests on Linux:** all of `scripts/check.sh` runs on Arch, and the tests that only macOS can pass skip themselves. They need `perl`, any `nc`, and an SSH server. A test may not rely on:

- **`nc -U`,** which not every `nc` has. `Home.join_command` in `packages/e2e/home.blood` stands in for it.
- **The user of this computer,** who may linger already (`loginctl`), or whose bash sets a title before each prompt.
- **A full Unix socket that refuses.** Linux has whoever comes next wait.

## A sandbox for commands: a plan

Not built. It should keep the promises of the [one on macOS](sandbox.md), or say clearly which it doesn't.

**Recommendation: Bubblewrap, after a trial of half a day on a real Ubuntu.** Landlock alone can't do it. It may come later as a second lock.

| What macOS closes | Bubblewrap | Landlock |
|---|---|---|
| Writing outside of the project | Yes: everything else is mounted read-only | Yes |
| `.git/config`, `.git/hooks` and such, with the rest of `.git` open | What is there: yes, mounted read-only. **What isn't there yet: no** | **No.** It only allows, a folder with all in it. It can't take a part out again |
| Our folder and the logins, for reading | Yes: an empty folder lies over them | Only by allowing everything around them, one by one |
| Our socket, Docker's and others | Yes, if their folders are hidden | Only from ABI 9 on. Ubuntu 24.04 has 4 and 26.04 has 8 |
| Signals to other programs | Yes, they can't be seen | Only from ABI 6 on |
| Other programs' environment | Yes, with a `/proc` of its own. macOS can't do that | Not looked into |
| The network: nothing | Yes | TCP only. UDP from ABI 10 on |
| The network: this computer only | **No.** It would be alone with a network of its own | Not by address, only by port |
| Folder for temporary files | A `/tmp` of its own | Has to be set, as on macOS |

**The hard part is what isn't there yet.** A read-only mount needs something to lie on. For a missing `.mcp.json` or `.git/commondir`, Bubblewrap would make an empty file in the project itself. A list of what is closed was also [the wrong way round](sandbox.md#what-building-it-showed) for `.git` on macOS, and the right way round doesn't work here: Git puts `index` and `HEAD` in place by renaming, so `.git` itself must be writable. The trial has to choose between:

1. Looking after each command, and moving away what is new among the closed names. Until then another program could read it.
2. Closing `.git` completely. Commits then run outside of the sandbox, with a question. Safe and simple, but it asks more often.

I would begin with 2 for `.git` and 1 for the other names, and say so in Settings.

### What each needs on Ubuntu

| | 24.04 | 25.10 | 26.04 |
|---|---|---|---|
| Kernel, without the newer ones that 24.04 offers too | 6.8 | 6.17 | 7.0 |
| Landlock, by that kernel's own pages | ABI 4 | ABI 7 | ABI 8 |
| `bubblewrap` | 0.9.0 | 0.11.0 | 0.11.1 |
| AppArmor's permission for it | **Not there.** It lies in `apparmor-profiles`, switched off | Comes with `apparmor` | Comes with `apparmor` |

- **On 24.04 the user has to do two things as administrator:** install `bubblewrap` and `apparmor-profiles`, then switch the profile on. We would show the commands and never run them. Switching off the whole limit (`kernel.apparmor_restrict_unprivileged_userns=0`) also helps, and we shouldn't advise it: it is there to protect the system.

  ```sh
  sudo apt install bubblewrap apparmor-profiles
  sudo cp /usr/share/apparmor/extra-profiles/bwrap-userns-restrict /etc/apparmor.d/
  sudo apparmor_parser -r /etc/apparmor.d/bwrap-userns-restrict
  ```

- **On 25.10 and later** `sudo apt install bubblewrap` should be enough.
- **Landlock needs nothing installed.** In Docker, neither was looked into.
- **Before each use** the server tries Bubblewrap once with an empty command. If that fails, the command doesn't run and says why, as on macOS.

Seen in the packages of Ubuntu's archive and in the kernel's documentation on 2026-12-27, not tried. The commands for 24.04 too.

### Sizes

- **Bubblewrap:** a package of 50 kB, 130 kB installed. It needs `libcap2` and `libselinux1`. We don't bring it along, so our server grows only by the code that writes its arguments. My guess is 10 to 20 kB. The Linux server has 8.77 MB of the 10 MB that we allow.
- **Landlock:** nothing to install. Our program would lock itself in and then start the command, which takes a little C. The guess is under 10 kB.

### Order

1. The trial on 24.04 and 26.04: Git, C, Rust, Python and npm, as was done on macOS, the time for each command, and both ways for closed names.
2. The rules, with the same tests as `sandbox_tests.blood`, which then run on both systems.
3. The setting for Linux servers, without "this computer only", and with the commands above where the permission is missing.
4. Landlock as a second lock where the kernel has enough of it, if the trial shows a gap that it closes.
