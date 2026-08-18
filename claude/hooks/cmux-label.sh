#!/bin/sh
# Colours the cmux workspace so parallel Claude sessions are distinguishable.
# Hashed from the workspace id, so a pane keeps its colour across restarts.
# Deliberately does not set the title: cmux auto-names workspaces from the
# conversation, which beats anything derivable here.
[ -n "$CMUX_WORKSPACE_ID" ] || exit 0

set -- Red Crimson Orange Amber Olive Green Teal Aqua Blue Navy Indigo Purple Magenta Rose Brown Charcoal
n=$(( $(printf %s "$CMUX_WORKSPACE_ID" | cksum | cut -d' ' -f1) % 16 + 1 ))
eval "color=\${$n}"

CMUX_QUIET=1 "${CMUX_CLAUDE_HOOK_CMUX_BIN:-cmux}" workspace-action \
  --action set-color --color "$color" >/dev/null 2>&1
exit 0
