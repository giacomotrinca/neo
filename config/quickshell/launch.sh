#!/usr/bin/env bash
# NEO — avvia (o riavvia) la shell quickshell (barra + pannelli).
set -e

# Killa eventuali istanze precedenti per evitare doppioni
pkill -x quickshell 2>/dev/null || true
sleep 0.3

# Avvia detached
setsid quickshell >/tmp/quickshell.log 2>&1 < /dev/null &
disown 2>/dev/null || true
