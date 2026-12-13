#!/usr/bin/env bash
# NEO · notifications.sh — cronologia notifiche (dunst) come array JSON.
# Output: [{id,appname,summary,body,urgency,icon,at},...]
# `at` è l'ora in secondi epoch. dunst resta il demone (bus DBus e popup).
export LC_ALL=C

if ! command -v dunstctl >/dev/null 2>&1 || ! command -v jq >/dev/null 2>&1; then
    echo '[]'
    exit 0
fi

# dunst conta i microsecondi dall'avvio: /proc/uptime li riporta all'orologio
read -r up _ < /proc/uptime

# dunstctl history -> {"type":"aa{sv}","data":[[ {notifica}, ... ]]}
# dove ogni notifica è {campo: {type, data}}. Il corpo può contenere markup.
out=$(dunstctl history 2>/dev/null | jq -c --argjson up "$up" '
    def plain: gsub("<[^>]*>"; "") | gsub("&lt;"; "<") | gsub("&gt;"; ">")
        | gsub("&quot;"; "\"") | gsub("&#39;|&apos;"; [39] | implode) | gsub("&amp;"; "&");
    [.data[][] |
    {id:      (.id.data // 0),
     appname: (.appname.data // ""),
     summary: (.summary.data // "" | plain),
     body:    (.body.data // "" | plain),
     urgency: (.urgency.data // "NORMAL"),
     icon:    (.icon_path.data // ""),
     at:      (now - $up + (.timestamp.data // 0) / 1000000 | floor)}]' 2>/dev/null)
echo "${out:-[]}"
