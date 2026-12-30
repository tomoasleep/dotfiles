#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
HOME=$(mktemp -d)
export HOME
trap 'rm -rf "$HOME"' EXIT
export PATH="$HOME/bin:$PATH"
mkdir -p "$HOME/bin" "$HOME/.config/opencode" "$HOME/.agents/skills/self-review"
printf '#!/bin/bash\nprintf "%%s\\n" "$@"\n' > "$HOME/bin/omalauncher"
chmod +x "$HOME/bin/omalauncher"
printf '{"theme":{"name":"system"}}\n' > "$HOME/.config/opencode/cli.json"
printf 'existing\n' > "$HOME/.config/opencode/AGENTS.md"
git config --global alias.co existing
git config --global credential.helper existing
for i in 1 2; do
  bash script/omalauncher.sh
done
[[ $(git config --global alias.co) == existing ]]
[[ $(git config --global credential.helper) == existing ]]
[[ $(git config --global alias.root) == rev-parse* ]]
[[ -d ~/.agents/skills/self-review && ! -L ~/.agents/skills/self-review ]]
[[ -f ~/.agents/skills/read-github-issue/SKILL.md ]]
[[ ! -e ~/.claude/settings.json ]]
[[ $(grep -c '^## Mobile' ~/.config/opencode/AGENTS.md) == 1 ]]
grep -q '^existing$' ~/.config/opencode/AGENTS.md
jq -e '.theme.name == "system" and .diffs.view == "unified"' ~/.config/opencode/cli.json
[[ $(~/.local/bin/onotify -title Test -subtitle A -message B) == $'notify\nTest\nA: B' ]]
