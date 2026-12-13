#!/usr/bin/env bash
# Toggle Intel Turbo Boost (no_turbo: 0=ON, 1=OFF).
# Il file è di root: se non è scrivibile chiede l'autorizzazione a polkit.
set -e
f=/sys/devices/system/cpu/intel_pstate/no_turbo
if [[ "$(cat "$f")" == "0" ]]; then next=1; state="off"; else next=0; state="on"; fi

if [[ -w "$f" ]]; then
  echo "$next" > "$f"
else
  echo "$next" | pkexec tee "$f" >/dev/null
fi
notify-send -i cpu "Turbo Boost" "→ $state" 2>/dev/null || true
