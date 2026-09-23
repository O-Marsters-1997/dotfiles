#!/usr/bin/env bash

set_remote () {
    # Get the remote URL
   remote_url=$(git remote show origin -n | grep "Fetch URL:" | awk '{print $3}')
   echo "Current remote url: $remote_url"

   if [ "$1" = "olly" ]; 
   then
      echo "changing to github.com"
      git config user.name $personal_username
      git config user.email $personal_email
      new_host="github.com"
   elif [ "$1" = "spec" ];
   then
       echo "changing to github-spec"
       git config user.name "olly-spec"
       git config user.email "olly@spectinga.com"
       new_host="github-spec"
   else
      echo "$1 is not a valid argument. Choose olly or spec"
      return
   fi
   
   host_name=$(echo "$remote_url" | awk -F[\@\:] '{print $2}')
   
   
   # Replace the host name
   new_url=${remote_url/$host_name/$new_host}
   echo $new_url
   
   # set remote url to be the new url
   git remote set-url origin $new_url
   
   }

set_remote $1