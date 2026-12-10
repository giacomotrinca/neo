#!/usr/bin/env bash
# Cicla i profili CPU power-profiles-daemon: power-saver -> balanced -> performance
set -e
current=$("$(dirname "$0")/cpu_profile.sh")

case "$current" in
  power-saver) next="balanced" ;;
  balanced)    next="performance" ;;
  performance) next="power-saver" ;;
  *)           next="balanced" ;;
esac

set_via_ppctl() {
  command -v powerprofilesctl >/dev/null 2>&1 && powerprofilesctl set "$1" 2>/dev/null
}
set_via_busctl() {
  for svc in net.hadess.PowerProfiles org.freedesktop.UPower.PowerProfiles; do
    path=${svc//./\/}; path="/${path}"
    busctl --system set-property "$svc" "$path" "$svc" ActiveProfile s "$1" 2>/dev/null && return 0
  done
  return 1
}

set_via_ppctl "$next" || set_via_busctl "$next" || exit 1

notify-send -i preferences-system-power "CPU profile" "→ $next" 2>/dev/null || true
