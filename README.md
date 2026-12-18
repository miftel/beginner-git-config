# beginner-git-config

A small, readable git configuration for people setting git up for the first
time. Plain files only: no package manager, no network calls, no build step.

## What it sets

- `pull.rebase = true` so `git pull` replays your work instead of creating a
  merge commit you did not ask for.
- `merge.ff = only` as a second guard against surprise merge commits.
- `fetch.prune = true` and `push.autoSetupRemote = true` to keep branches
  tidy without extra flags.
- Colour for `status`, `branch` and `diff`, with `color.ui = auto` so piped
  output stays clean.
- A global ignore list for editor and OS leftovers.
- Short aliases (`git st`, `git sw`, `git graph`) in a separate include.

## Install

```
git clone https://github.com/miftel/beginner-git-config
cd beginner-git-config
./install.sh --dry-run
./install.sh
```

Existing files are moved aside with a `.backup.<timestamp>` suffix, and a
second run changes nothing. Set `XDG_CONFIG_HOME` if your config lives
outside `~/.config`.

## Check it worked

```
./scripts/doctor.sh
```

The doctor script verifies the files exist and that the important keys hold
the expected values. It exits non-zero when something is missing.

## Caveats

- `user.email` is not set here; set it per machine.
- `core.autocrlf = input` suits macOS and Linux; Windows users may prefer
  `true`.
- Your own `[alias]` entries still win over the ones shipped here.

## Tests

```
./tests/run.sh
```

Tests run against a temporary `HOME`, so your real dotfiles are untouched.
