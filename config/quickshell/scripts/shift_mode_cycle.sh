#!/usr/bin/env bash
# Cicla shift_mode: eco -> comfort -> turbo
set -e
F=/sys/devices/platform/msi-ec/shift_mode
current=$(cat "$F" 2>/dev/null)

case "$current" in
  eco)     next="comfort" ;;
  comfort) next="turbo" ;;
  turbo)   next="eco" ;;
  *)       next="comfort" ;;
esac

echo "$next" > "$F"
notify-send -i preferences-system-power "Shift mode" "→ $next" 2>/dev/null || true
