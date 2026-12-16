#!/bin/bash
# Battery percentage and icon for hyprlock. Prints nothing without a battery.
b=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -1)
[ -n "$b" ] || exit 0
p=$(cat "$b/capacity"); s=$(cat "$b/status")
icons=("󰂎" "󰁺" "󰁻" "󰁼" "󰁽" "󰁾" "󰁿" "󰂀" "󰂁" "󰁹")
i=$((p / 10)); [ "$i" -gt 9 ] && i=9
if [ "$s" = Charging ]; then echo "$p% 󰂄"; else echo "$p% ${icons[$i]}"; fi
