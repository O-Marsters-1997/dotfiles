### -------------- EXPORT -------------- ###
export ZSH="$HOME/.oh-my-zsh"
export NVM_DIR=~/.nvm
export MANPATH="/usr/local/man:$MANPATH"
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
*":$PNPM_HOME:"*) ;;
*) export PATH="$PNPM_HOME:$PATH" ;;
esac
export PATH="$HOME/.config/zsh/scripts/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

export GOPATH=$HOME
export PATH=$PATH:/usr/local/go/bin:$GOPATH/bin
export PYENV_ROOT="$HOME/.pyenv"
command -v pyenv >/dev/null || export PATH="$PYENV_ROOT/bin:$PATH"

export EDITOR=nano
export VISUAL=nano
export GOPRIVATE=github.com/eucalyptusvc/*
export GITHUB_ACCESS_TOKEN=$(security find-generic-password -a $USER -s "gh-packages" -w 2>/dev/null)

### -------------- SOURCE -------------- ###
for FILE in "$HOME"/.config/zsh/aliases/*; do
  [ -r "$FILE" ] && source "$FILE"
done

for func in ~/.config/zsh/functions/*.sh; do
  [ -r "$func" ] && source "$func"
done

source ~/.config/zsh/plugins.sh
source $(brew --prefix nvm)/nvm.sh
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
command -v nvm >/dev/null && nvm use default --silent >/dev/null 2>&1
ZSH_THEME="robbyrussell"
source $ZSH/oh-my-zsh.sh

### -------------- PATH -------------- ###
PATH=$(brew --prefix)/opt/findutils/libexec/gnubin:$PATH
PATH=~/documents/bin:$PATH
export PATH=$PATH:/usr/local/bin

command -v pyenv >/dev/null && eval "$(pyenv init -)"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

### -------------- GCLOUD -------------- ###
if [ -f "$(brew --prefix)/Caskroom/google-cloud-sdk/latest/google-cloud-sdk/path.zsh.inc" ]; then
  source "$(brew --prefix)/Caskroom/google-cloud-sdk/latest/google-cloud-sdk/path.zsh.inc"
  source "$(brew --prefix)/Caskroom/google-cloud-sdk/latest/google-cloud-sdk/completion.zsh.inc"
fi

### -------------- FUNCTIONS -------------- ###

wtnew() {
  # usage: wtnew <branch> <path> [<start-point>]
  if [ "$#" -lt 2 ]; then
    echo "usage: wtnew <branch> <path> [<start-point>]" >&2
    return 2
  fi

  local branch="$1"
  local path="$2"
  local start_point="${3:-main}"
  local repo_root
  repo_root="$(git rev-parse --show-toplevel)"
  local workspace_file="$HOME/worktrees.code-workspace"

  echo "🧱 Creating worktree '$branch' at '$path' (base: $start_point)..."
  git worktree add -b "$branch" "$path" "$start_point" || return $?

  echo "🧩 Regenerating workspace..."
  gen-wt-workspace "$repo_root" "$workspace_file"

  echo "🚀 Opening workspace in VS Code..."
  code --reuse-window "$workspace_file"

  echo "✅ Created '$branch' → $path and refreshed VS Code workspace."
}

### -------------- CMUX TERMINAL RECOVERY -------------- ###
precmd_stty_sane() { stty sane 2>/dev/null }
precmd_functions+=(precmd_stty_sane)

TRAPWINCH() {
  stty sane 2>/dev/null
  zle && zle reset-prompt
}

### -------------- TREEPAD -------------- ###
command -v tp >/dev/null && { eval "$(tp shell-init)"; eval "$(tp completion zsh)"; }
export PATH="/opt/homebrew/bin:$PATH"

# pnpm
export PNPM_HOME="/Users/olly/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

[ -f /Users/olly/.claude/completions/reflect.zsh ] && source /Users/olly/.claude/completions/reflect.zsh
export NOTION_API_TOKEN=
export NOTION_API_TOKEN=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
