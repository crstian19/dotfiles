#!/bin/bash

# origin: swww example script
# This script will randomly go through the files of a directory, setting it
# up as the wallpaper at regular intervals
#
# NOTE: this script is in bash (not posix shell), because the RANDOM variable
# we use is not defined in posix
dir=~/Pictures/Wallhaven
# Edit bellow to control the images transition
export AWWW_TRANSITION_FPS=144
export AWWW_TRANSITION_STEP=2
# This controls (in seconds) when to switch to the next image
INTERVAL=1800
once="once"
if [ "$1" == "$once" ]; then
	find "$dir" -maxdepth 1 -type f\
	| while read -r img; do
		if [ "$img" != "$dir" ];then
			echo "$((RANDOM % 1000)):$img"
		fi
	done \
	| sort -n | cut -d':' -f2- \
	| while read -r img; do
	echo "$img"
		awww img "$img"
		break
	done

else

	while true; do
		find "$dir" -maxdepth 1 -type f\
			| while read -r img; do
				if [ "$img" != "$dir" ];then
					echo "$((RANDOM % 1000)):$img"
				fi
			done \
			| sort -n | cut -d':' -f2- \
			| while read -r img; do
			echo "$img"
				awww img "$img"
				sleep $INTERVAL
			done
	done
fi



