#!/usr/bin/env bash
# Restituisce il fan_mode MSI EC corrente (auto/silent/advanced)
cat /sys/devices/platform/msi-ec/fan_mode 2>/dev/null || echo "unknown"
