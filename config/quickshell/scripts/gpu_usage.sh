#!/usr/bin/env bash
# Intel iGPU usage percentage only

GPU_DIR="/sys/class/drm/card1"
FREQ_FILE="$GPU_DIR/gt_act_freq_mhz"
MAX_FREQ_FILE="$GPU_DIR/gt_max_freq_mhz"

freq=$(cat "$FREQ_FILE" 2>/dev/null || echo "0")
max_freq=$(cat "$MAX_FREQ_FILE" 2>/dev/null || echo "1")

if [[ "$freq" == "0" || -z "$freq" ]]; then
    echo "0"
    exit 0
fi

if command -v intel_gpu_top >/dev/null 2>&1; then
    raw=$(intel_gpu_top -J -s 2000 -n 1 2>/dev/null)
    usage=$(echo "$raw" | jq -r '.[0].engines."Render/3D".busy // empty' 2>/dev/null)
fi

if [[ -z "$usage" ]]; then
    pct=$(( freq * 100 / max_freq ))
    if (( pct < 10 )); then usage="0"; else usage="$pct"; fi
fi

min_freq=$(cat "$GPU_DIR/gt_RPn_freq_mhz" 2>/dev/null || echo "0")
if (( freq <= min_freq + 50 )) || (( ${usage%.*} < 5 )); then
    echo "0"
else
    printf "%.0f\n" "${usage}"
fi
