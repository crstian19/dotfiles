#!/bin/bash
# weather.sh [city] : weather for WEATHER_CITY (from ~/.config/waybar/local.env), cached 30 min.
# Prints nothing when no city is set or the network is down; never looks up the location by IP.
[ -f "$HOME/.config/waybar/local.env" ] && . "$HOME/.config/waybar/local.env"
[ -n "${WEATHER_CITY:-}" ] || exit 0
if [ "${1:-}" = city ]; then echo "$WEATHER_CITY"; exit 0; fi
c="${XDG_CACHE_HOME:-$HOME/.cache}/hyprlock-weather"
if [ -z "$(find "$c" -mmin -30 2>/dev/null)" ]; then
  curl -fsm 4 "https://wttr.in/${WEATHER_CITY// /+}?format=%c+%t" 2>/dev/null | tr -s ' ' >"$c.tmp" && mv "$c.tmp" "$c"
fi
cat "$c" 2>/dev/null
