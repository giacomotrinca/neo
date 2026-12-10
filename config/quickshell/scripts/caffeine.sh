#!/usr/bin/env bash
# caffeine.sh [status|toggle] — tiene sveglio il PC congelando hypridle (SIGSTOP/SIGCONT).
set -u

pid=$(pidof hypridle 2>/dev/null | awk '{print $1}')
[ -n "$pid" ] || { [ "${1:-}" = "status" ] && echo "off"; exit 0; }

stopped() { grep -q '^State:.*T' "/proc/$pid/status" 2>/dev/null; }

case "${1:-toggle}" in
  status)
    if stopped; then echo "on"; else echo "off"; fi
    ;;
  toggle)
    if stopped; then kill -CONT "$pid" 2>/dev/null; else kill -STOP "$pid" 2>/dev/null; fi
    ;;
esac
