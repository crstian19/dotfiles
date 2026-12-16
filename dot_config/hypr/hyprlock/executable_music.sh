#!/bin/bash
# music.sh title|artist|status : the active MPRIS player, or an idle text when nothing plays.
st=$(playerctl status 2>/dev/null)
if [ "$st" != Playing ] && [ "$st" != Paused ]; then
  case "${1:-}" in title) echo "Nothing playing" ;; status) echo "󰝛" ;; esac
  exit 0
fi
case "${1:-}" in
  title)  playerctl metadata title 2>/dev/null | cut -c1-28 ;;
  artist) playerctl metadata artist 2>/dev/null | cut -c1-30 ;;
  status) if [ "$st" = Playing ]; then echo "󰏤"; else echo "󰐊"; fi ;;
esac
