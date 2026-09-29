#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_home="$(mktemp -d)"
trap 'rm -rf "$test_home"' EXIT

mkdir -p "$test_home/.codex"
printf 'existing config\n' > "$test_home/.codex/config.toml"
HOME="$test_home" bash "$repo/codex/install.sh" >/dev/null

test "$(readlink "$test_home/.codex/config.toml")" = "$repo/codex/config.toml"
test "$(readlink "$test_home/.codex/AGENTS.md")" = "$repo/codex/AGENTS.md"
test "$(readlink "$test_home/.codex/rules/default.rules")" = "$repo/codex/rules/default.rules"
test "$(cat "$test_home/.codex/config.toml.bak")" = 'existing config'

HOME="$test_home" bash "$repo/codex/install.sh" >/dev/null
test "$(readlink "$test_home/.codex/config.toml")" = "$repo/codex/config.toml"
