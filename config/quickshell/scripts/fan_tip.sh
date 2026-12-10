#!/usr/bin/env bash
# Tooltip ventole: mode + cooler_boost + RPM CPU/GPU
mode=$(cat /sys/devices/platform/msi-ec/fan_mode 2>/dev/null || echo "?")
boost=$(cat /sys/devices/platform/msi-ec/cooler_boost 2>/dev/null || echo "?")
cpu=$(cat /sys/devices/platform/msi-ec/cpu/realtime_fan_speed 2>/dev/null || echo "?")
gpu=$(cat /sys/devices/platform/msi-ec/gpu/realtime_fan_speed 2>/dev/null || echo "?")
if [ "$boost" = "on" ]; then boost_txt=" · boost"; else boost_txt=""; fi
echo "Fan: ${mode}${boost_txt} · CPU ${cpu}% / GPU ${gpu}% — click: cicla mode · destro: toggle boost"
