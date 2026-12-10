#!/usr/bin/env bash
# Restituisce lo shift_mode MSI EC corrente (eco/comfort/turbo/unspecified)
cat /sys/devices/platform/msi-ec/shift_mode 2>/dev/null || echo "unknown"
