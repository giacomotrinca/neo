#!/usr/bin/env bash
# Toggle monitoring NVIDIA dGPU.
# on  -> la barra polla nvidia-smi, la dGPU resta attiva
# off -> niente polling, la dGPU può entrare in RTD3 e spegnersi
set -e

STATE="${EWW_NV_MON_STATE:-/tmp/eww-nvidia-mon}"

# file assente = off: il primo clic deve accendere
if [[ "$(cat "$STATE" 2>/dev/null)" != "on" ]]; then
    echo "on" > "$STATE"
    notify-send -a "NEO" -i "gpu-card" "NVIDIA dGPU" "Monitoring ON — dGPU attiva" >/dev/null 2>&1 || true
else
    echo "off" > "$STATE"
    notify-send -a "NEO" -i "gpu-card" "NVIDIA dGPU" "Monitoring OFF — la dGPU può spegnersi (RTD3)" >/dev/null 2>&1 || true
fi
