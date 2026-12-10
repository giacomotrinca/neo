#!/usr/bin/env bash
# Tooltip turbo: stato + freq corrente (picco core) e limite configurato
state=$("$(dirname "$0")/turbo.sh")
fmax_khz=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq 2>/dev/null || echo 0)
fmax_ghz=$(awk -v k="$fmax_khz" 'BEGIN { printf "%.1f", k/1000000 }')
# Frequenza reale attuale: picco tra i core da sysfs (kHz, affidabile con HWP/intel_pstate)
fcur_khz=$(cat /sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq 2>/dev/null | sort -n | tail -1)
if [ -n "$fcur_khz" ] && [ "$fcur_khz" != "0" ]; then
  fcur_ghz=$(awk -v k="$fcur_khz" 'BEGIN { printf "%.2f", k/1000000 }')
  echo "Turbo Boost: $state · ora ${fcur_ghz} GHz · max ${fmax_ghz} GHz — click: toggle"
else
  echo "Turbo Boost: $state · max ${fmax_ghz} GHz — click: toggle"
fi
