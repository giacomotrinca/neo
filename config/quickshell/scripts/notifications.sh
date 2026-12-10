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

# dunstctl history -> {"type":"aa{sv}","data":[[ {...}, ... ], ...]}
# Ogni notifica è una lista di voci {nome: {data: valore}}; le appiattiamo.
dunstctl history 2>/dev/null | jq -c '[.data[] |
    [.[] | to_entries[] | {key: .key, value: (.value.data // .value)}]
    | from_entries
    | {appname: (.appname // "app"),
       summary: (.summary // ""),
       body:    (.body // ""),
       urgency: (.urgency // 1)}]' 2>/dev/null || echo '[]'
