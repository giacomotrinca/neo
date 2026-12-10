#!/usr/bin/env bash
# Intel iGPU temperature proxy (shares die with CPU on iGPUs)
# Falls back to CPU package temperature

TGPU=$(cat /sys/class/thermal/thermal_zone3/temp 2>/dev/null || echo "0")
if [[ "$TGPU" != "0" ]]; then
    printf "%.0f\n" "$(echo "$TGPU / 1000" | bc)"
else
    echo "N/A"
fi
