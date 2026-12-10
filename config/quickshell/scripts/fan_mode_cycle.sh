#!/usr/bin/env bash
# Cicla fan_mode: auto -> silent -> advanced
set -e
F=/sys/devices/platform/msi-ec/fan_mode
current=$(cat "$F" 2>/dev/null)

case "$current" in
  auto)     next="silent" ;;
  silent)   next="advanced" ;;
  advanced) next="auto" ;;
  *)        next="auto" ;;
esac

echo "$next" > "$F"
notify-send -i fan "Fan mode" "→ $next" 2>/dev/null || true
