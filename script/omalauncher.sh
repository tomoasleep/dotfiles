#!/bin/bash
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
command -v omalauncher >/dev/null
command -v jq >/dev/null

link_if_free() {
  if [[ -e $2 || -L $2 ]]; then
    [[ $1 -ef $2 ]] || printf 'Keeping existing %s\n' "$2" >&2
    return
  fi
  ln -s "$1" "$2"
}

git_default() {
  if ! git config --global --get "$1" >/dev/null; then
    git config --global "$1" "$2"
  fi
}

git_default ghq.root '~/.ghq'
keys=$(git config --file config/.gitconfig --name-only --get-regexp '^(alias\.|user\.(name|email)$|rebase\.autosquash$|init\.defaultbranch$)')
while read -r key; do
  case "$key" in
    alias.review|alias.see) continue ;;
  esac
  value=$(git config --file config/.gitconfig --get "$key")
  git_default "$key" "$value"
done <<< "$keys"

mkdir -p ~/.local/bin ~/.agents/skills ~/.config/opencode
link_if_free "$PWD/bin/onotify" "$HOME/.local/bin/onotify"
for pack in "$PWD/config/agent-packs" "$HOME/.ghq/github.com/tomoasleep/private-utils/tomoasleep/agent-packs"; do
  for skill in "$pack"/*/skills/*; do
    [[ -f $skill/SKILL.md ]] || continue
    case ${skill##*/} in
      anpop-notify|cmux-workspace|obsidian-cli|sd-image-generation) continue ;;
    esac
    link_if_free "$skill" "$HOME/.agents/skills/${skill##*/}"
  done
done

cd ~/.config/opencode
if [[ ! -L cli.json ]]; then
  [[ -e cli.json ]] || echo '{}' > cli.json
  tmp=$(mktemp ./cli.json.XXXXXX)
  trap 'rm -f "$tmp"' EXIT
  jq -e '{
    session: {sidebar: "hide"},
    diffs: {view: "unified", tree: false, wrap: "word"}
  } * .' cli.json > "$tmp"
  if ! cmp -s "$tmp" cli.json; then
    mv "$tmp" cli.json
  fi
fi

if [[ ! -L AGENTS.md ]] && ! grep -qs '^## Mobile (omalauncher)$' AGENTS.md; then
  cat >> AGENTS.md <<'EOF'

## Mobile (omalauncher)

- スマホで読みやすいよう、結論を先に書き、横に広い表は避ける。
- 質問や計画の確認はこのチャットで行う。Plannotator Inbox は明示された場合だけ使う。
- 長時間の処理が終わったときは `onotify -title OpenCode -message '処理が完了しました'` で通知する。通知に機密情報を含めない。
- Obsidian は端末上の Vault を直接扱う。PC 専用の CLI や常駐サービスを前提にしない。
EOF
fi
