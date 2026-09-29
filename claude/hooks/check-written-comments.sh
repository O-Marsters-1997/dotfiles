#!/usr/bin/env bash
INPUT=$(cat)
FILE=$(jq -r '.tool_input.file_path // empty' <<<"$INPUT")
[ -n "$FILE" ] || exit 0

case "$FILE" in
*.go | *.ts | *.tsx | *.js | *.jsx | *.rs) PATTERN='^[[:space:]]*(//|/\*)' ;;
*.py) PATTERN='^[[:space:]]*#' ;;
*) exit 0 ;;
esac

DIRECTIVES='^[[:space:]]*(//[[:space:]]*(go:|\+build|prettier-ignore)|/\*[[:space:]]*prettier-ignore|#!|#[[:space:]]*(fmt:|-\*-))'

case $(jq -r '.tool_name' <<<"$INPUT") in
Edit)
	NEW=$(jq -r '.tool_input.new_string // empty' <<<"$INPUT")
	OLD=$(jq -r '.tool_input.old_string // empty' <<<"$INPUT")
	;;
MultiEdit)
	NEW=$(jq -r '.tool_input.edits[]?.new_string' <<<"$INPUT")
	OLD=$(jq -r '.tool_input.edits[]?.old_string' <<<"$INPUT")
	;;
Write)
	NEW=$(jq -r '.tool_input.content // empty' <<<"$INPUT")
	DIR=$(dirname "$FILE")
	REL=$(git -C "$DIR" ls-files --full-name -- "$FILE" 2>/dev/null)
	OLD=$([ -n "$REL" ] && git -C "$DIR" show "HEAD:$REL" 2>/dev/null)
	;;
*) exit 0 ;;
esac

ADDED=$(grep -vxFf <(printf '%s\n' "$OLD" | grep -v '^[[:space:]]*$') <<<"$NEW" |
	grep -E "$PATTERN" | grep -vE "$DIRECTIVES")
[ -z "$ADDED" ] && exit 0

printf 'This edit added comment lines to %s:\n%s\n\nApply ~/.claude/rules/comments.md now: delete each one unless it is a doc comment on an exported identifier, a load-bearing directive, or names a constraint from outside the repo. If the code needs the comment to be understood, fix the code instead.\n' "$FILE" "$ADDED" >&2
exit 2
