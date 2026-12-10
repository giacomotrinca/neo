#!/usr/bin/env bash
# Power manager: toggles CPU governor via pkexec
# Usage: power-manager.sh status|toggle

GOV="/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor"

case "${1:-status}" in
    status)
        current=$(cat "$GOV" 2>/dev/null)
        if [[ "$current" == "powersave" ]]; then
            echo "active"
        else
            echo "inactive"
        fi
        ;;
    toggle)
        current=$(cat "$GOV" 2>/dev/null)
        if [[ "$current" == "powersave" ]]; then
            pkexec bash -c "for g in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do echo schedutil > \$g; done" 2>/dev/null
            notify-send "Power mode" "→ Performance" 2>/dev/null || true
        else
            pkexec bash -c "for g in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do echo powersave > \$g; done" 2>/dev/null
            notify-send "Power mode" "→ Powersave" 2>/dev/null || true
        fi
        ;;
esac
