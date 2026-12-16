#!/usr/bin/env bash
set -euo pipefail

# Self-locating: this repo is the source of truth, wherever it happens to be
# checked out (e.g. ~/config/dotfiles). We don't rely on a hardcoded path.
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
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

# zsh/.zshrc and plugins.sh hardcode ~/.dotfiles/... paths for aliases,
# functions, and scripts. Keep that convention working regardless of where
# this repo actually lives, by pointing ~/.dotfiles at it (unless something
# real is already there).
if [ -L "$HOME/.dotfiles" ] || [ ! -e "$HOME/.dotfiles" ]; then
  ln -sfn "$DOTFILES" "$HOME/.dotfiles"
  echo "linked $HOME/.dotfiles -> $DOTFILES"
else
  echo "warning: $HOME/.dotfiles exists and is not a symlink; leaving it alone" >&2
fi

CURSOR_DIR="$HOME/Library/Application Support/Cursor/User"

link "$DOTFILES/zsh/.zshrc"                   "$HOME/.zshrc"
link "$DOTFILES/zsh"                          "$HOME/.config/zsh"
link "$DOTFILES/cmux/settings.json"            "$HOME/.config/cmux/settings.json"
link "$DOTFILES/cmux/cmux.json"                "$HOME/.config/cmux/cmux.json"
link "$DOTFILES/ghostty/config"                "$HOME/.config/ghostty/config"
link "$DOTFILES/hl"                            "$HOME/.config/hl"
link "$DOTFILES/nvim"                          "$HOME/.config/nvim"
link "$DOTFILES/cursor/settings.json"          "$CURSOR_DIR/settings.json"
link "$DOTFILES/cursor/keybindings.json"       "$CURSOR_DIR/keybindings.json"
link "$DOTFILES/cursor/snippets"               "$CURSOR_DIR/snippets"

echo "Done. Backups (if any) in $BACKUP_DIR"

# Claude Code has its own installer (links into ~/.claude/).
bash "$DOTFILES/claude/install.sh"
bash "$DOTFILES/codex/install.sh"
