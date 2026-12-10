#!/usr/bin/env bash
# BRACIA · weather.sh — meteo OpenWeather (metrico, italiano).
# Configurazione:
#   ~/.config/quickshell/scripts/.owm_key    -> chiave API (openweathermap.org)
#   ~/.config/quickshell/scripts/.owm_city  -> nome città (es. "Roma")
# Senza questi file emette un placeholder.
export LC_ALL=C

# lingua: NEO_LANG se presente, altrimenti il locale di sistema
lang=${NEO_LANG:-${LANG%%.*}}
case "$lang" in
    it*) wl=it; msg="configura .owm_key e .owm_city" ;;
    *)   wl=en; msg="set .owm_key and .owm_city" ;;
esac

KEY_FILE="$HOME/.config/quickshell/scripts/.owm_key"
CITY_FILE="$HOME/.config/quickshell/scripts/.owm_city"

if [[ ! -f "$KEY_FILE" || ! -f "$CITY_FILE" ]]; then
    echo "{\"temp\":\"--\",\"desc\":\"$msg\",\"icon\":\"󰖙\"}"
    exit 0
fi

key=$(<"$KEY_FILE")
city=$(<"$CITY_FILE")

data=$(curl -s --max-time 8 "https://api.openweathermap.org/data/2.5/weather?q=${city}&appid=${key}&units=metric&lang=$wl" 2>/dev/null)
temp=$(echo "$data" | jq -r '.main.temp // "--"')
desc=$(echo "$data" | jq -r '.weather[0].description // ""')
code=$(echo "$data" | jq -r '.weather[0].id // 800')

case "$code" in
    2*)            icon="󰖓" ;;   # temporale
    3*|5*)         icon="󰖖" ;;   # pioggia
    6*)            icon="󰖔" ;;   # neve
    7*)            icon="󰖑" ;;   # foschia
    800)           icon="󰖙" ;;   # sereno
    80*)           icon="󰖂" ;;   # nuvoloso
    *)             icon="󰖙" ;;
esac

jq -n --arg t "$temp" --arg d "$desc" --arg i "$icon" '{temp:$t,desc:$d,icon:$i}'
