#!/usr/bin/env bash
# Tooltip shift mode
mode=$(cat /sys/devices/platform/msi-ec/shift_mode 2>/dev/null || echo "?")
echo "Shift mode: $mode — click: cicla (eco · comfort · turbo)"
