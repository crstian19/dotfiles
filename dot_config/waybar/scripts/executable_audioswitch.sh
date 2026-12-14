#!/usr/bin/env bash
# Cycle the default PipeWire/Pulse output to the next available sink
# and move currently playing streams to it.
mapfile -t sinks < <(pactl list short sinks | awk '{print $2}')
(( ${#sinks[@]} )) || exit 1
current=$(pactl get-default-sink)
next=${sinks[0]}
for i in "${!sinks[@]}"; do
  if [[ ${sinks[$i]} == "$current" ]]; then
    next=${sinks[$(( (i + 1) % ${#sinks[@]} ))]}
    break
  fi
done
pactl set-default-sink "$next"
pactl list short sink-inputs | awk '{print $1}' | xargs -r -I{} pactl move-sink-input {} "$next"
desc=$(pactl list sinks | awk -v n="$next" '$1=="Name:"{f=($2==n)} f && $1=="Description:"{sub(/^[ \t]*Description: /,""); print; exit}')
command -v notify-send >/dev/null && notify-send -t 2000 "Salida de audio" "${desc:-$next}"
