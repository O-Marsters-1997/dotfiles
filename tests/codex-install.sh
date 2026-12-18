#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_home="$(mktemp -d)"
trap 'rm -rf "$test_home"' EXIT

mkdir -p "$test_home/.codex/rules"
printf 'existing config\n' > "$test_home/.codex/config.toml"
printf 'old agents\n' > "$test_home/old-agents.md"
ln -s "$test_home/old-agents.md" "$test_home/.codex/AGENTS.md"
printf 'local approvals\n' > "$test_home/.codex/rules/default.rules"
HOME="$test_home" bash "$repo/codex/install.sh" >/dev/null

test "$(cat "$test_home/.codex/config.toml")" = 'existing config'
test ! -L "$test_home/.codex/AGENTS.md"
test "$(cat "$test_home/.codex/AGENTS.md")" = 'old agents'
test "$(readlink "$test_home/.codex/rules/shared.rules")" = "$repo/codex/rules/shared.rules"
test "$(cat "$test_home/.codex/rules/default.rules")" = 'local approvals'

rm "$test_home/.codex/config.toml"
HOME="$test_home" bash "$repo/codex/install.sh" >/dev/null
test ! -L "$test_home/.codex/config.toml"
cmp -s "$test_home/.codex/config.toml" "$repo/codex/config.toml"
