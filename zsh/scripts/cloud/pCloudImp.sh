#!/usr/bin/env bash

set -e

# Setting variables
cloud_dir="/home/ollymarsters/pCloudDrive/Documents/Live Documents/"
local_dir="/home/ollymarsters/Documents"

# run the sync
rsync -arv --delete --delete-excluded  \
  --filter=':- .gitignore' \
  --exclude='node_modules' \
  --exclude='.git'  \
  --exclude='.DS_Store' \
  --chmod='F-w' \
  "$cloud_dir" "$local_dir"

echo "Done syncing"
