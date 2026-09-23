#!/bin/bash

state=`osascript -e 'tell application "Spotify" to player state as string'`

if [ "$state" == "paused" ]
then
 spotify play
else
 spotify pause
fi
