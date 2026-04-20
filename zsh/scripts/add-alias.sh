#!/usr/bin/env zsh

ALIASES_DIR="$HOME/.dotfiles/zsh/aliases"
DEFAULT_FILE="misc.sh"
target_file="$DEFAULT_FILE"

usage() {
  echo "Usage: add-alias [-f <file>] [alias_name] [command]"
  echo ""
  echo "  -f <file>   Target file in aliases/ (default: misc.sh)"
  echo "  -h          Show this help"
  echo ""
  echo "Available files: $(ls "$ALIASES_DIR" | tr '\n' ' ')"
}

while getopts ":f:h" opt; do
  case $opt in
    f)
      if [[ -f "$ALIASES_DIR/$OPTARG" ]]; then
        target_file="$OPTARG"
      else
        echo "Warning: '$OPTARG' not found in aliases/ — using $DEFAULT_FILE"
      fi
      ;;
    h)
      usage
      exit 0
      ;;
    \?)
      echo "Unknown option: -$OPTARG"
      usage
      exit 1
      ;;
  esac
done

shift $((OPTIND - 1))

alias_name="${1:-}"
alias_cmd="${2:-}"

if [[ -z "$alias_name" ]]; then
  read "alias_name?Alias name: "
fi

if [[ -z "$alias_cmd" ]]; then
  read "alias_cmd?Command: "
fi

[[ -s "$ALIASES_DIR/$target_file" && -n "$(tail -c1 "$ALIASES_DIR/$target_file")" ]] && printf '\n' >> "$ALIASES_DIR/$target_file"
echo "alias ${alias_name}=\"${alias_cmd}\"" >> "$ALIASES_DIR/$target_file"

echo "Added to ${target_file}: alias ${alias_name}=\"${alias_cmd}\""
