#!/bin/sh
# dpms.sh enable|disable : screen power through Hyprland's Lua dispatcher
exec hyprctl dispatch "hl.dsp.dpms({ action = \"$1\" })"
