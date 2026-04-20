#!/usr/bin/env bash
set -euo pipefail

DOTFILES="${DOTFILES:-$HOME/.dotfiles}"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ]; then
    ln -sfn "$src" "$dst"
  elif [ -e "$dst" ]; then
    mkdir -p "$BACKUP_DIR"
    mv "$dst" "$BACKUP_DIR/"
    ln -s "$src" "$dst"
  else
    ln -s "$src" "$dst"
  fi
  echo "linked $dst -> $src"
}

CURSOR_DIR="$HOME/Library/Application Support/Cursor/User"

link "$DOTFILES/zsh/.zshrc"                   "$HOME/.zshrc"
link "$DOTFILES/cmux/settings.json"            "$HOME/.config/cmux/settings.json"
link "$DOTFILES/cmux/cmux.json"                "$HOME/.config/cmux/cmux.json"
link "$DOTFILES/ghostty/config"                "$HOME/.config/ghostty/config"
link "$DOTFILES/treepad/config.toml"           "$HOME/.config/treepad/config.toml"
link "$DOTFILES/cursor/settings.json"          "$CURSOR_DIR/settings.json"
link "$DOTFILES/cursor/keybindings.json"       "$CURSOR_DIR/keybindings.json"
link "$DOTFILES/cursor/snippets"               "$CURSOR_DIR/snippets"

echo "Done. Backups (if any) in $BACKUP_DIR"
