SAFEHOUSE_APPEND_PROFILE="$HOME/.config/agent-safehouse/local-overrides.sb"
CLAUDE_BIN_NOT_CMUX_SHIM="$HOME/.local/bin/claude"

safe() { safehouse --add-dirs-ro="$HOME/Documents/coding" --append-profile="$SAFEHOUSE_APPEND_PROFILE" "$@"; }
safekeys() { safe --env-pass=OPENAI_API_KEY,ANTHROPIC_API_KEY,GEMINI_API_KEY "$@"; }
safe-claude() { safe "$CLAUDE_BIN_NOT_CMUX_SHIM" --dangerously-skip-permissions "$@"; }
