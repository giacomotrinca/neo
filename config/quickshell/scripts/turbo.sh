#!/usr/bin/env bash
# Stato turbo boost: "on" se /sys/.../no_turbo == 0
f=/sys/devices/system/cpu/intel_pstate/no_turbo
[[ -r "$f" ]] || { echo "n/a"; exit 0; }
[[ "$(cat "$f")" == "0" ]] && echo "on" || echo "off"
