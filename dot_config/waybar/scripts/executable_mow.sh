#!/bin/bash

while true; do

  output=$(mow report battery)

  battery_level=$(echo "$output" | grep -oP '\d+(?=%)')

  icon=""
 
  if (( battery_level >= 80 )); then
    icon=
  elif (( battery_level >= 50 )); then
    icon=
  elif (( battery_level >= 20 )); then
    icon=
  else
    icon=
  fi

  json_output=" $battery_level% $icon"

  echo "$json_output"

  # Wait for 30 minutes before executing the script again
  sleep 1800
done
