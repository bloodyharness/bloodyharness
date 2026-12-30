# Security

## Report a problem

Please don't open a public issue for something that could harm people. Use GitHub's private form instead: **Security > Report a vulnerability** at [the repository](https://github.com/bloodyharness/bloodyharness/security/advisories/new). Only the maintainers see it.

What helps:

- the version (Settings shows it) and your system
- what someone can do with it, and what they need for that
- the steps, or a small example

Never send real keys, passwords or private conversations. We answer as soon as we can, tell you what we found, and name you in the release notes if you want that. This is a free project, so there are no rewards.

## Which versions

Only the newest release gets repairs. To update, run the install command from the [README](README.md#install) again.

## What to expect of the app

- **It runs with your rights.** Models and coding agents can read, change and run what you let them. The app asks first, unless you turned that off. A question is no sandbox: what you allow has all your rights.
- **Our server listens on a socket that only your user can open,** never on the network. Other machines are reached through your own `ssh`.
- **Keys** are in a file that only your user can read, or in environment variables. They aren't encrypted there. [Why](docs/decisions/0003-api-keys-in-a-file.md).
- **Programs for remote machines** are only installed if their checksum is the one that came with the app.

So these are problems worth reporting: something that runs or changes files without the question that should have come, a key or a hidden value that ends up in a log, a reply or another program, another user of the computer who gets in, and a download that is used although it isn't ours.
