#!/usr/bin/env bash
# Tooltip CPU profile: profilo attivo + governor + EPP
profile=$("$(dirname "$0")/cpu_profile.sh")
gov=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || echo "?")
epp=$(cat /sys/devices/system/cpu/cpu0/cpufreq/energy_performance_preference 2>/dev/null || echo "?")
echo "CPU profile: $profile · gov $gov · EPP $epp — click: cicla"
