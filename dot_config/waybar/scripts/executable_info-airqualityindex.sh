#!/bin/sh

. "$HOME/.config/waybar/secrets.env"  # WAQI_TOKEN, kept out of git
TOKEN="$WAQI_TOKEN"
# Local, non-secret settings (WEATHER_CITY). Without a city, WAQI locates by IP.
[ -f "$HOME/.config/waybar/local.env" ] && . "$HOME/.config/waybar/local.env"
CITY="${WEATHER_CITY:-}"

API="https://api.waqi.info/feed"

red=$'\e[1;31m'
grn=$'\e[1;32m'
yel=$'\e[1;33m'
blu=$'\e[1;34m'
mag=$'\e[1;35m'
cyn=$'\e[1;36m'
end=$'\e[0m'
GREEN='\033[0;32m'
if [ -n "$CITY" ]; then
    aqi=$(curl -sf "$API/$CITY/?token=$TOKEN")
else
    aqi=$(curl -sf "$API/here/?token=$TOKEN")
fi

if [ -n "$aqi" ]; then
    if [ "$(printf "$aqi" | jq -r '.status')" = "ok" ]; then
        aqi=$(printf "$aqi" | jq '.data.aqi')

        if [ "$aqi" -lt 50 ]; then
            printf " $aqi "
        elif [ "$aqi" -lt 100 ]; then
            printf " $aqi"
        elif [ "$aqi" -lt 150 ]; then
            printf " $aqi"
        elif [ "$aqi" -lt 200 ]; then
            printf " $aqi"
        elif [ "$aqi" -lt 300 ]; then
            printf " $aqi"
        else
            printf " $aqi"
        fi
    else
        printf "$aqi" | jq -r '.data'
    fi
fi
