#!/usr/bin/env bash
set -e

# Setting variables
# Need separate vars for push and pull. Need to make sure that local files include pull before push takes place.

# Pull folders
local_pull_dir="$HOME/Documents"
cloud_pull_dir="$HOME/pCloud Drive/Documents/Live Documents/"

# Push folders
local_push_dir="$HOME/Documents/"
cloud_push_dir="$HOME/pCloud Drive/Documents/Live Documents"

#Functions
confirm_bring_in_files () {
  echo "Would you like to also pull in files that exist in the cloud but not on local file system"
  read -r confirmation
  if [[ $confirmation == [Yy] || $confirmation == "yes" ]]; then
    echo "Proceeing with pulling in files"
    rsync -arv \
      --update \
      --filter=':- .gitignore' \
      --exclude='node_modules' \
      --exclude='.DS_Store' \
      --chmod='F-w' \
    "$cloud_pull_dir" "$local_pull_dir"
    echo "pull completed"
  else
    echo "Continuing without additional files"
    rsync -arv \
      --existing \
      --update \
      --filter=':- .gitignore' \
      --exclude='node_modules' \
      --exclude='.DS_Store' \
      --chmod='F-w' \
      "$cloud_pull_dir" "$local_pull_dir"
    echo "pull completed"
  fi
}

excluded_files=$(rsync -n -r --itemize-changes "$cloud_pull_dir" "$local_push_dir" | awk '/^>f/ {print substr($0, index($0,$NF))}')
echo $excluded_files

confirm_bring_in_files

# Performing push
echo "Performing push to remote files"

rsync -arv --delete --delete-excluded  \
  --filter=':- .gitignore' \
  --exclude='node_modules' \
  --exclude='.DS_Store' \
  --chmod='F-w' \
  "$local_push_dir" "$cloud_push_dir"

echo "Done syncing"