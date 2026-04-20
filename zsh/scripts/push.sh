#! /bin/bash
branch="$(git symbolic-ref --short HEAD)"
echo "Current branch: $branch"

read -p "Enter commit message: " commit_message

git add .
git commit -m "$commit_message"

echo "Commited changed to $branch: $commit_message"

git push origin $branch

echo "pushed changes to $branch"
