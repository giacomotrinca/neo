#!/usr/bin/env bash
# Toggle cooler_boost
set -e
F=/sys/devices/platform/msi-ec/cooler_boost
current=$(cat "$F" 2>/dev/null)
[[ "$current" == "on" ]] && next="off" || next="on"
echo "$next" > "$F"
notify-send -i fan "Cooler Boost" "→ $next" 2>/dev/null || true
