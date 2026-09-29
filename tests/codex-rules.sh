#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
rules="$repo/codex/rules/default.rules"

expect_allow() {
  codex execpolicy check --rules "$rules" -- "$@" | jq -e '.decision == "allow"' >/dev/null
}

expect_unmatched() {
  codex execpolicy check --rules "$rules" -- "$@" | jq -e '.matchedRules == []' >/dev/null
}

expect_allow git status --short
expect_allow rtk git diff HEAD
expect_allow gh pr view 42
expect_allow pnpm run typecheck
expect_allow aws cloudformation describe-stacks
expect_unmatched git push
expect_unmatched git branch -D old-branch
expect_unmatched pnpm install
