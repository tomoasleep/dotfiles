# dotfiles

## Getting Started

```
curl -fsSL https://link.nemunemu3.dev/setup | sh
```

## omalauncher

From this checkout on the phone, with mise, jq and GitHub authentication:

```bash
DOTFILES_NO_CLONE=1 DOTFILES_OMALAUNCHER=1 bash script/setup.sh
```

This installs ghq, fills missing Git defaults (including author identity),
links onotify and selected skills, and adds mobile OpenCode defaults.
Existing Git and CLI values win. Reruns add missing links without pruning.
Run `bash test/omalauncher.sh` for an isolated smoke test.

Optional personal skills: run once before setup or rerun setup afterwards.
Sparse checkout limits the working tree; Git still stores repository metadata.

```bash
repo="$HOME/.ghq/github.com/tomoasleep/private-utils"
git clone --no-checkout --filter=blob:none --depth=1 https://github.com/tomoasleep/private-utils.git "$repo"
git -C "$repo" sparse-checkout set --no-cone '/tomoasleep/agent-packs/*/skills/'
git -C "$repo" checkout
```
