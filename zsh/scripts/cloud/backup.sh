#!/usr/bin/env bash
set -e

# Setting variables
# Push folders
local_dir="$HOME/Documents/"
cloud_dir="$HOME/pCloud Drive/Documents/Backup"

rsync -arv --delete --delete-excluded  \
  --filter=':- .gitignore' \
  --exclude='node_modules' \
  --exclude='.DS_Store' \
  --chmod='F-w' \
  "$local_dir" "$cloud_dir"

echo "Done syncing"