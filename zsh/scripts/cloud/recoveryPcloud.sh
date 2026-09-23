#!/usr/bin/env bash

set -e

# Setting variables
local_dir="$HOME/Documents/Live Documents/Coding-Practice"
dest_dir="$HOME"

# run the sync
rsync -ar --delete --delete-excluded  \
  --filter=':- .gitignore' \
  --exclude='node_modules' \
  --exclude='.git'  \
  --exclude='.DS_Store' \
  --chmod='F-w' \
  "$local_dir" "$dest_dir"

echo "Done syncing"
