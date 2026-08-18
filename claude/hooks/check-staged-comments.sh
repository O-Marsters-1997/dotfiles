#!/usr/bin/env bash
# Blocks `git commit` when the staged diff adds comment lines, prompting a
# clean-comments pass.
#
# Blocks at most once per staged state: if the pass leaves the diff unchanged
# because every comment was legitimate, the retry goes through instead of
# looping.

INPUT=$(cat)
CMD=$(jq -r '.tool_input.command // empty' <<<"$INPUT")

[[ "$CMD" =~ (^|[^[:alnum:]_-])git[[:space:]]+commit([[:space:]]|$) ]] || exit 0

EXTS=('*.go' '*.ts' '*.tsx' '*.js' '*.jsx' '*.py' '*.rs')

STAGED=$(git diff --cached --name-only --diff-filter=ACM -- "${EXTS[@]}" 2>/dev/null)
[ -z "$STAGED" ] && exit 0

DIFF=$(git diff --cached --diff-filter=ACM -- "${EXTS[@]}" 2>/dev/null)
grep -qE '^\+[[:space:]]*(//|/\*|#)' <<<"$DIFF" || exit 0

REPO=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
STATE="${TMPDIR:-/tmp}/claude-comment-check-$(shasum <<<"$REPO" | cut -c1-12)"
HASH=$(shasum <<<"$DIFF" | cut -d' ' -f1)
[ "$(cat "$STATE" 2>/dev/null)" = "$HASH" ] && exit 0
echo "$HASH" >"$STATE"

printf 'Staged diff adds comment lines in:\n%s\n\nRun the clean-comments skill on these files, then commit again. Comments that explain why, document non-obvious behaviour, or record an external constraint should stay; if all of them do, the retry will go through.\n' "$STAGED" >&2
exit 2
