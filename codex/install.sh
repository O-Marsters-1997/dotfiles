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

seed_local_copy() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ]; then
    cp "$(readlink "$dst")" "$dst.tmp" 2>/dev/null || cp "$src" "$dst.tmp"
    mv "$dst.tmp" "$dst"
    echo "unlinked $dst, kept as a local file"
  elif [ ! -e "$dst" ]; then
    cp "$src" "$dst"
    echo "seeded $dst from $src"
  fi
}

seed_local_copy "$dotfiles_dir/config.toml" "$codex_dir/config.toml"
seed_local_copy "$dotfiles_dir/AGENTS.md" "$codex_dir/AGENTS.md"
link "$dotfiles_dir/rules/shared.rules" "$codex_dir/rules/shared.rules"
