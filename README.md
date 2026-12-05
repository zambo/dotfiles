# dotfiles

macOS configs, one [GNU Stow](https://www.gnu.org/software/stow/) package per tool. Each package mirrors `$HOME`, so `fish/.config/fish` links to `~/.config/fish`.

## Setup

```sh
brew install stow lefthook gitleaks fish shellcheck jq yq taplo
git clone git@github.com:zambo/dotfiles.git ~/_/dotfiles
cd ~/_/dotfiles
./bootstrap.sh            # link every package and install git hooks
./bootstrap.sh fish nvim  # or only some packages
```

`nvim-opener` has its own `install.sh`. `root_configs` is not stowed.

Configs are live symlinks into this checkout, so **switching branches changes the running config immediately**. Commit or stash before you switch.

## Per-machine values

This repo is public. Nothing personal, work-related or secret goes in tracked files.

| What | Where (untracked) |
|---|---|
| Env vars, API keys (`FUELIX_API_KEY`, `NTFY_*`, `JIRA_*`) | `~/.env.global`, loaded by `fish/conf.d/00-env.fish` |
| Fish overrides | `~/.config/fish/config.local.fish` |
| Git overrides, e.g. a different `user.signingkey` | `~/.config/gitconfig.local` |
| Taskwarrior sync | `task/.config/task/sync.rc` |

## Checks

`lefthook` runs these on every commit: gitleaks (with an employer-identifiers rule in `.gitleaks.toml`), fish syntax, shellcheck, JSON/YAML/TOML validity, and a 1 MB file size limit. CI runs the same checks on every tracked file, plus gitleaks over the full history.

```sh
lefthook run pre-commit --all-files
```

Known historical findings that are not secrets are listed in `.gitleaksignore`.
