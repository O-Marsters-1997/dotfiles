Collect the inline review comments out of the SKILL.md at $ARGUMENTS and act on the prompt that comes back.

This is the backstop path for `skill-review`. That tool writes comments into the SKILL.md as it goes and has its own Submit button — but the comments are in the file, so they can always be collected without it. If Submit ever fails, this still works. Never tell the user to re-enter comments; read the file.

**Process:**

1. Resolve the file. `$ARGUMENTS` is a path to a SKILL.md. If empty, ask which skill.
2. Run `skill-review handoff <path>`. This is the same code path the Submit button uses, so the two can never disagree about the payload shape, the comment schema, or which threads have already been handed off. Do not reconstruct the payload by hand — the schema is configurable, so any list of fields written down here would go stale.
   - If the binary is missing, install it with `go install ./cmd/skill-review` from the `improve-skills` repo, then retry.
   - If it says there is nothing to hand off, say so and stop. Do not invent suggestions.
3. Do what the prompt it printed says. That is either "use `<skill>` with the payload in `<file>`" when an updater skill is configured, or the instructions spelled out in full when one is not.
4. Once the suggestions have actually been applied, run the `mv` the prompt gives you. Until you do, those threads stay pending and a later run will propose them all over again.

**Do not** edit the SKILL.md yourself here, and do not mark any thread resolved — the human resolves threads in `skill-review` once they've seen the result. This command only reads.
