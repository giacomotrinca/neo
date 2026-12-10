#!/usr/bin/env bash
# NEO — uptime.sh · secondi di attività (la formattazione vive in QML/I18n).
set -u
awk '{ printf "%d", $1 }' /proc/uptime
