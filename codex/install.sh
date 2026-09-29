#!/usr/bin/env bash
set -euo pipefail

dotfiles_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
codex_dir="${CODEX_HOME:-$HOME/.codex}"

link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    mv "$dst" "$dst.bak"
  fi
  ln -sfn "$src" "$dst"
  echo "linked $dst -> $src"
}

link "$dotfiles_dir/config.toml" "$codex_dir/config.toml"
link "$dotfiles_dir/AGENTS.md" "$codex_dir/AGENTS.md"
link "$dotfiles_dir/rules/default.rules" "$codex_dir/rules/default.rules"
link "$dotfiles_dir/../claude/rules/comments.md" "$codex_dir/comments.md"
