#!/usr/bin/env bash
# Restituisce il profilo CPU attivo di power-profiles-daemon.
# Output: power-saver | balanced | performance | unknown

# Tenta powerprofilesctl (richiede python-gobject)
if command -v powerprofilesctl >/dev/null 2>&1; then
  p=$(powerprofilesctl get 2>/dev/null)
  if [[ -n "$p" ]]; then
    echo "$p"
    exit 0
  fi
fi

# Fallback via D-Bus (busctl) — funziona anche se python-gobject manca
for svc in net.hadess.PowerProfiles org.freedesktop.UPower.PowerProfiles; do
  path=${svc//./\/}; path="/${path}"
  v=$(busctl --system get-property "$svc" "$path" "$svc" ActiveProfile 2>/dev/null | awk -F'"' '{print $2}')
  if [[ -n "$v" ]]; then
    echo "$v"
    exit 0
  fi
done

echo "unknown"
