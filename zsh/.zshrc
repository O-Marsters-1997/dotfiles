### -------------- EXPORT -------------- ###
  export ZSH="$HOME/.oh-my-zsh"
  export NVM_DIR=~/.nvm
  export MANPATH="/usr/local/man:$MANPATH"
  export BUN_INSTALL="$HOME/.bun"
  export PATH="$BUN_INSTALL/bin:$PATH"
  export PNPM_HOME="/Users/olly/Library/pnpm"
  case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
  esac
  export PATH="$HOME/.dotfiles/zsh/scripts/bin:$PATH"

  ### -------------- SOURCE -------------- ###
  # Load aliases (with proper file checking to prevent verbose output)
  for FILE in /Users/olly/.dotfiles/zsh/aliases/*; do
    [ -r "$FILE" ] && source "$FILE"
  done

  # Load custom functions
  for func in ~/.dotfiles/zsh/functions/*.sh; do
    [ -r "$func" ] && source "$func"
  done

  source ~/.dotfiles/zsh/plugins.sh
  source $(brew --prefix nvm)/nvm.sh
  ZSH_THEME="robbyrussell"
  source $ZSH/oh-my-zsh.sh

  ### -------------- PATH -------------- ###

  # Adding to the path
  PATH=$(brew --prefix)/opt/findutils/libexec/gnubin:$PATH
  PATH=~/documents/bin:$PATH
  PATH=~/.dotfiles/zsh/scripts:$PATH
  export PATH=$PATH:/usr/local/bin

  # Script files
  PATH=~/documents/bin/:$PATH
  export PYENV_ROOT="$HOME/.pyenv"
  command -v pyenv >/dev/null || export PATH="$PYENV_ROOT/bin:$PATH"
  eval "$(pyenv init -)"

  # bun completions
  [ -s "/Users/olly/.bun/_bun" ] && source "/Users/olly/.bun/_bun"

  export GOPATH=$HOME
  export PATH=$PATH:/usr/local/go/bin
  export PATH=$PATH:/usr/local/go/bin:$GOPATH/bin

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
  
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

### -------------- TREEPAD -------------- ###
eval "$(tp shell-init)"
eval "$(tp completion zsh)"
