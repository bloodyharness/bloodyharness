# Contributing

Thank you for helping. Reports, ideas, tests on other systems and code are all welcome.

## Report something

[Open an issue](https://github.com/bloodyharness/bloodyharness/issues/new/choose). The form asks for what we need. For anything that could harm people, see [SECURITY.md](SECURITY.md).

## Change something

For anything bigger than a small repair, open an issue first, so that nobody works for nothing.

1. Get [Blood](https://github.com/anomalyco/blood) 0.0.28, and build the app as the [README](README.md#build-it-yourself) says. What you build keeps its own data and doesn't touch an installed app.
2. Read [docs/README.md](docs/README.md). It shows where things are, and [ways of working](docs/ways-of-working.md) has our habits.
3. Try things without an account: `build/bloodyharness --demo` pretends everything, and [the mock server](docs/reference/mock-openai.md) stands in for a provider.
4. Write a test that fails without your change. Run `blood check` and `blood test` while you work.
5. Run `scripts/check.sh` before you ask for a merge. It does everything, also the slow tests.
6. For what one can see, run `scripts/gallery.sh` and look at the pictures in `build/gallery`, also with `GALLERY_THEME=light` and `GALLERY_THEME=narrow`. Add those that changed to your request.
7. Update `docs/` with the code, and add a line to [CHANGELOG.md](CHANGELOG.md) if people will notice the change.

## What we care about

- **Plain words.** Texts in the app say what happens and what one can do, in short sentences and without jargon.
- **Nothing gets lost.** A message, a setting or a thread survives a crash, a lost connection and a full disk.
- **No surprises.** The app asks before something can't be undone, and says honestly when it doesn't know.
- **Fast and small.** No browser engine, and no new dependency without a good reason.

What you send is published under the [MIT licence](LICENSE).
