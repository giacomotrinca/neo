#!/usr/bin/env bash
# Toggle Intel Turbo Boost (no_turbo: 0=ON, 1=OFF)
set -e
f=/sys/devices/system/cpu/intel_pstate/no_turbo
cur=$(cat "$f")
if [[ "$cur" == "0" ]]; then
  echo 1 > "$f"
  state="off"
else
  echo 0 > "$f"
  state="on"
fi
notify-send -i cpu "Turbo Boost" "→ $state" 2>/dev/null || true
