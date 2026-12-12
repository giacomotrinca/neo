#!/usr/bin/env bash
# BRACIA · notifications.sh — cronologia notifiche (dunst) come array JSON.
# Output: [{appname,summary,body,urgency},...]
# Nota: dunst resta il demone (gestisce il bus DBus e i popup); qui leggiamo
# la cronologia per il centro notifiche EWW.
export LC_ALL=C

if ! command -v dunstctl >/dev/null 2>&1 || ! command -v jq >/dev/null 2>&1; then
    echo '[]'
    exit 0
fi

# dunstctl history -> {"type":"aa{sv}","data":[[ {notifica}, ... ]]}
# dove ogni notifica è {campo: {type, data}}.
dunstctl history 2>/dev/null | jq -c '[.data[][] |
    {appname: (.appname.data // "app"),
     summary: (.summary.data // ""),
     body:    (.body.data // ""),
     urgency: (.urgency.data // "NORMAL")}]' 2>/dev/null || echo '[]'
