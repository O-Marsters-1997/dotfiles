---
allowed-tools: Bash(cmux workspace-action:*)
argument-hint: <title> [Colour]
description: Label this cmux workspace so it's identifiable among parallel sessions
---

Label the current cmux workspace: $ARGUMENTS

Run `cmux workspace-action --action rename --title "<title>"`. It defaults to
`$CMUX_WORKSPACE_ID`, so no `--workspace` flag is needed.

If the arguments end with one of these colour names, also run
`cmux workspace-action --action set-color --color <Colour>` and drop it from the title:
Red, Crimson, Orange, Amber, Olive, Green, Teal, Aqua, Blue, Navy, Indigo,
Purple, Magenta, Rose, Brown, Charcoal.

With no arguments, invent a short title from what this session has been working on.

Reply with just the title you set.
