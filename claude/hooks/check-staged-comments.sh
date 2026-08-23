#!/usr/bin/env bash
# Blocks `git commit` when the staged diff adds comment lines, prompting a
# clean-comments pass.
#
# The only way past is CC_COMMENTS_REVIEWED=1 on the commit itself. An earlier
# design let an unchanged retry through, which made the block a nudge the agent
# cleared by running the same command twice. The override keeps "I checked,
# they all earn their place" as a deliberate, greppable act instead.

INPUT=$(cat)
CMD=$(jq -r '.tool_input.command // empty' <<<"$INPUT")

[[ "$CMD" =~ (^|[^[:alnum:]_-])git[[:space:]]+(-C[[:space:]]+[^[:space:]]+[[:space:]]+)?commit([[:space:]]|$) ]] || exit 0
[[ "$CMD" =~ CC_COMMENTS_REVIEWED=1 ]] && exit 0

# The hook process's own cwd is not where the command runs: `git -C <path>` and
# a leading `cd <path> &&` both retarget it, and the session cwd is what git
# would see otherwise.
if [[ "$CMD" =~ git[[:space:]]+-C[[:space:]]+([^[:space:]]+) ]]; then
	DIR="${BASH_REMATCH[1]}"
elif [[ "$CMD" =~ ^[[:space:]]*cd[[:space:]]+([^[:space:]\&\;]+) ]]; then
	DIR="${BASH_REMATCH[1]}"
else
	DIR=$(jq -r '.cwd // empty' <<<"$INPUT")
fi
DIR="${DIR%\"}" && DIR="${DIR#\"}"
DIR="${DIR/#\~/$HOME}"
[ -d "$DIR" ] || DIR=.

# `#` opens a comment in Python only. Applied to the rest it reads Rust
# attributes (#[derive]) and JS private fields (#count) as comments.
SLASH_EXTS=('*.go' '*.ts' '*.tsx' '*.js' '*.jsx' '*.rs')
HASH_EXTS=('*.py')

STAGED=$(git -C "$DIR" diff --cached --name-only --diff-filter=ACM -- "${SLASH_EXTS[@]}" "${HASH_EXTS[@]}" 2>/dev/null)
[ -z "$STAGED" ] && exit 0

# comments.md permits directives outright, so a new build-tagged file or a lint
# pragma must not read as a comment to clean.
DIRECTIVES='^\+[[:space:]]*(//[[:space:]]*(go:|\+build|nolint|lint:ignore|@ts-|eslint-|prettier-ignore|biome-ignore|deno-lint)|/\*[[:space:]]*(eslint|prettier|biome)|#!|#[[:space:]]*(type:|noqa|pragma:|fmt:|mypy:|ruff:|pylint:|flake8:|-\*-))'

ADDED=$( {
	grep -E '^\+[[:space:]]*(//|/\*)' <<<"$(git -C "$DIR" diff --cached --diff-filter=ACM -- "${SLASH_EXTS[@]}" 2>/dev/null)"
	grep -E '^\+[[:space:]]*#' <<<"$(git -C "$DIR" diff --cached --diff-filter=ACM -- "${HASH_EXTS[@]}" 2>/dev/null)"
} | grep -vE "$DIRECTIVES")
[ -z "$ADDED" ] && exit 0

printf 'Staged diff adds comment lines in:\n%s\n\nRun the clean-comments skill on these files, then commit again.\nThe standard is ~/.claude/rules/comments.md.\n\nIf every comment already earns its place, say so and commit with the override:\n  CC_COMMENTS_REVIEWED=1 git commit ...\n' "$STAGED" >&2
exit 2
