#!/usr/bin/env bash

set -e

# Setting variables
local_dir="$HOME/Documents/Coding-Practice"
dest_dir="$HOME/pCloud Drive/Documents/Live Documents"

# run the sync
rsync -arv --delete --delete-excluded  \
  --filter=':- .gitignore' \
  --exclude='node_modules' \
  --exclude='.DS_Store' \
  --chmod='F-w' \
  "$local_dir" "$dest_dir"

echo "Done syncing"
