#!/usr/bin/env sh

# Cursor Workspace - Quick workspace opener for git worktrees
# Add this function to your ~/.zshrc or ~/.bashrc

cw() {
    echo "DEBUG: cw function called"
    local input="$1"

    # Check if we're in a git repository
    if ! git rev-parse --show-toplevel >/dev/null 2>&1; then
        echo "❌ Not in a git repository"
        return 1
    fi

    # DEBUG: Show worktree list output
    echo "DEBUG: git worktree list --porcelain output:"
    git worktree list --porcelain
    echo ""

    # Auto-detect main repository (works from any worktree)
    # The main repo is the one with a .git directory (not a .git file)
    echo "DEBUG: Checking worktree paths for .git directory:"
    local main_repo_root="$(git worktree list --porcelain | awk '/^worktree / {print $2}' | while read -r wt_path; do
        echo "DEBUG:   Checking: $wt_path"
        if [ -d "$wt_path/.git" ]; then
            echo "DEBUG:   Found .git directory at: $wt_path"
            echo "$wt_path"
            break
        else
            echo "DEBUG:   No .git directory at: $wt_path"
        fi
    done)"

    echo "DEBUG: main_repo_root = '$main_repo_root'"

    local repo_name="$(basename "$main_repo_root" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9-]/-/g')"
    echo "DEBUG: repo_name = '$repo_name'"

    local workspace_dir="$HOME/${repo_name}-workspaces"
    echo "DEBUG: workspace_dir = '$workspace_dir'"
    echo ""

    # Check if workspace directory exists
    if [ ! -d "$workspace_dir" ]; then
        echo "❌ No workspace directory found: $workspace_dir"
        echo "💡 Run ./scripts/gen-worktree-workspaces.sh to generate workspaces"
        return 1
    fi

    # If no input provided, auto-detect current worktree and open its workspace
    if [ -z "$input" ]; then
        local current_branch="$(git branch --show-current)"
        if [ -z "$current_branch" ]; then
            echo "❌ Could not detect current branch"
            echo "💡 Use 'cw list' to see available workspaces"
            return 1
        fi

        # Convert current branch name to workspace filename format
        local branch_clean="$(echo "$current_branch" | sed 's/[\/\\:*?"<>|]/-/g')"
        local current_workspace="$workspace_dir/${repo_name}-${branch_clean}.code-workspace"

        if [ -f "$current_workspace" ]; then
            echo "🚀 Opening workspace for current branch: $current_branch"
            cursor "$current_workspace"
            return 0
        else
            echo "❌ No workspace found for current branch: $current_branch"
            echo "💡 Available workspaces:"
            ls "$workspace_dir"/*.code-workspace 2>/dev/null | sed "s|.*/${repo_name}-||; s|\.code-workspace$||" | sort | sed 's/^/  • /'
            return 1
        fi
    fi

    # Special command to list all workspaces
    if [ "$input" = "list" ]; then
        echo "📋 Available workspaces for $repo_name:"
        ls "$workspace_dir"/*.code-workspace 2>/dev/null | sed "s|.*/${repo_name}-||; s|\.code-workspace$||" | sort | sed 's/^/  • /'
        return 0
    fi

    # Try exact match first
    local exact_match="$workspace_dir/${repo_name}-${input}.code-workspace"
    if [ -f "$exact_match" ]; then
        echo "🚀 Opening $(basename "$exact_match")"
        cursor "$exact_match"
        return 0
    fi

    # Find workspaces that end with the input (fuzzy matching)
    local matches="$(ls "$workspace_dir"/${repo_name}-*.code-workspace 2>/dev/null | grep -E "${input}\.code-workspace$")"
    local match_count="$(echo "$matches" | grep -c . 2>/dev/null || echo 0)"

    if [ "$match_count" -eq 1 ]; then
        echo "🚀 Opening $(basename "$matches")"
        cursor "$matches"
    elif [ "$match_count" -gt 1 ]; then
        echo "🔍 Multiple matches found for '$input':"
        echo "$matches" | sed "s|.*/${repo_name}-||; s|\.code-workspace$||" | sed 's/^/  • /'
        echo ""
        echo "💡 Be more specific or choose from the options above"
    else
        echo "❌ No workspace found matching '$input'"
        echo ""
        echo "📋 Available workspaces:"
        ls "$workspace_dir"/*.code-workspace 2>/dev/null | sed "s|.*/${repo_name}-||; s|\.code-workspace$||" | sort | sed 's/^/  • /'
    fi
}

# Optional: Add tab completion for workspace names (bash)
_cw_completion() {
    if git rev-parse --show-toplevel >/dev/null 2>&1; then
        local main_repo_root="$(git worktree list --porcelain | awk '/^worktree / {print $2}' | while read -r wt_path; do
            if [ -d "$wt_path/.git" ]; then
                echo "$wt_path"
                break
            fi
        done)"
        local repo_name="$(basename "$main_repo_root" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9-]/-/g')"
        local workspace_dir="$HOME/${repo_name}-workspaces"
        if [ -d "$workspace_dir" ]; then
            local workspaces="$(ls "$workspace_dir"/${repo_name}-*.code-workspace 2>/dev/null | sed "s|.*/${repo_name}-||; s|\.code-workspace$||")"
            COMPREPLY=($(compgen -W "list $workspaces" -- "${COMP_WORDS[COMP_CWORD]}"))
        fi
    fi
}

# Enable tab completion
if [ -n "$BASH_VERSION" ]; then
    complete -F _cw_completion cw
elif [ -n "$ZSH_VERSION" ] && command -v compdef >/dev/null 2>&1; then
    compdef '_files -W "$HOME/$(basename "$(git rev-parse --show-toplevel 2>/dev/null)" | tr "[:upper:]" "[:lower:]" | sed "s/[^a-z0-9-]/-/g" 2>/dev/null)-workspaces" -g "*.code-workspace"' cw
fi

# Usage Examples:
# cw                        # Opens workspace for current branch/worktree
# cw list                   # Lists all available workspaces
# cw main                   # Opens new-api-main.code-workspace
# cw update-models          # Opens new-api-task-update-models.code-workspace
# cw listing-scarcity       # Opens new-api-task-listing-scarcity-queries.code-workspace

# Installation:
# 1. Copy this function to your ~/.zshrc or ~/.bashrc
# 2. Run: source ~/.zshrc (or source ~/.bashrc)
# 3. Use: cw <workspace-suffix>
