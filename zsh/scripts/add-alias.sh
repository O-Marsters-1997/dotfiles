#!/usr/bin/env zsh

ALIASES_FILE="$HOME/.config/zsh/aliases/misc.sh"

read "alias_name?Alias name: "
read "alias_cmd?Command: "

echo "alias ${alias_name}=\"${alias_cmd}\"" >> "$ALIASES_FILE"
chmod +x "$ALIASES_FILE"

echo "Added: alias ${alias_name}=\"${alias_cmd}\""
