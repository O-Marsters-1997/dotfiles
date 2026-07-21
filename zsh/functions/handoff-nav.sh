#!/usr/bin/env sh

# Handoff navigation — quick lookup for agent handoff docs.
# Companion to the `handoff` skill. Handoffs live at the plain workspace root
# so any agent in any sub-repo reaches them by the same absolute path.

HANDOFF_DIR="$HOME/Documents/plain/.claude/handoffs"

# handoffs — list handoffs, newest first
handoffs() {
    if [ -d "$HANDOFF_DIR" ]; then
        ls -lt "$HANDOFF_DIR"
    else
        echo "no handoffs yet ($HANDOFF_DIR)"
    fi
}

# hgrep <pattern> — search the text of all handoffs
hgrep() {
    if [ -z "$1" ]; then
        echo "usage: hgrep <pattern>"
        return 1
    fi
    grep -rniI "$1" "$HANDOFF_DIR"
}

# handoff-latest — print the LATEST pointer
handoff-latest() {
    cat "$HANDOFF_DIR/LATEST.md" 2>/dev/null || echo "no LATEST.md yet ($HANDOFF_DIR)"
}

# handoffs-for <repo> — list handoffs targeting a given repo (the __to__<repo>__ segment)
handoffs-for() {
    if [ -z "$1" ]; then
        echo "usage: handoffs-for <repo>   e.g. handoffs-for support-app"
        return 1
    fi
    ls -lt "$HANDOFF_DIR" 2>/dev/null | grep -- "__to__$1__" || echo "no handoffs targeting '$1'"
}
