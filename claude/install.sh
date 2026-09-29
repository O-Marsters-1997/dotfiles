#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

link() {
  local src="$1" dst="$2"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    echo "  backing up $dst → $dst.bak"
    mv "$dst" "$dst.bak"
  fi
  ln -sfn "$src" "$dst"
  echo "  linked $dst"
}

echo "Installing Claude config from $DOTFILES_DIR"

link "$DOTFILES_DIR/settings.json"          "$CLAUDE_DIR/settings.json"
link "$DOTFILES_DIR/CLAUDE.md"              "$CLAUDE_DIR/CLAUDE.md"
link "$DOTFILES_DIR/RTK.md"                 "$CLAUDE_DIR/RTK.md"
link "$DOTFILES_DIR/statusline-command.sh"  "$CLAUDE_DIR/statusline-command.sh"
link "$DOTFILES_DIR/hooks"                  "$CLAUDE_DIR/hooks"
link "$DOTFILES_DIR/rules"                  "$CLAUDE_DIR/rules"
link "$DOTFILES_DIR/output-styles"          "$CLAUDE_DIR/output-styles"

mkdir -p "$CLAUDE_DIR/commands"
for f in "$DOTFILES_DIR/commands"/*; do
  link "$f" "$CLAUDE_DIR/commands/$(basename "$f")"
done

echo "Done."
