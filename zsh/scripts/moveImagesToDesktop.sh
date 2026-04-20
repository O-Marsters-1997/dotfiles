#!/usr/bin/env bash

echo "Would you like to clear your downloads"
read varname

if [ "$varname" = "y" ]; then
   echo "clearing contents of Downloads folder"
   rm -rf ~/Downloads/*
else
   echo "Choosing not to empty downloads at this stage"
fi

if [ -e ~/Desktop/* ]; then
   echo "Moving contents of Desktop to Downloads"
   cd ~/Downloads && pwd
   mv ~/Desktop/* ~/Downloads
else
   echo "Cannot move as Desktop folder is empty"
fi 


