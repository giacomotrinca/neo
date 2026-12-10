#!/usr/bin/env bash
# Toggle monitoring NVIDIA dGPU.
# on  -> la barra polla nvidia-smi, la dGPU resta attiva
# off -> niente polling, la dGPU può entrare in RTD3 e spegnersi
set -e

STATE="${EWW_NV_MON_STATE:-/tmp/eww-nvidia-mon}"

if [[ -f "$STATE" ]] && [[ "$(cat "$STATE" 2>/dev/null)" == "off" ]]; then
    echo "on" > "$STATE"
    notify-send -a "eww" -i "gpu-card" "NVIDIA dGPU" "Monitoring ON — dGPU attiva" >/dev/null 2>&1 || true
else
    echo "off" > "$STATE"
    notify-send -a "eww" -i "gpu-card" "NVIDIA dGPU" "Monitoring OFF — la dGPU può spegnersi (RTD3)" >/dev/null 2>&1 || true
fi
