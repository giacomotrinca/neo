#!/usr/bin/env bash
# kb_layout.sh — layout tastiera attivo (status) / ciclo tra i layout (cycle)
# Uso: kb_layout.sh [status|cycle]

device="at-translated-set-2-keyboard"

# Se la tastiera di default non esiste, ricava quella principale (main: true)
if ! hyprctl devices -j 2>/dev/null | jq -e --arg d "$device" '.keyboards[] | select(.name == $d)' >/dev/null 2>&1; then
  device=$(hyprctl devices -j 2>/dev/null | jq -r '[.keyboards[] | select(.main == true)][0].name // empty')
  if [[ -z "$device" ]]; then
    device=$(hyprctl devices -j 2>/dev/null | jq -r '[.keyboards[] | select(.name | test("keyboard";"i"))][0].name // empty')
  fi
fi

case "${1:-status}" in
  cycle)
    hyprctl switchxkblayout "$device" next >/dev/null 2>&1
    ;;
  *)
    # layout attivo come codice breve (es. "IT" da "it,us" + active_layout_index)
    hyprctl devices -j 2>/dev/null | jq -r --arg d "$device" '
      .keyboards[] | select(.name == $d) |
      ( (.layout // "") | split(",") ) as $lays |
      ( .active_layout_index // 0 ) as $idx |
      ($lays[$idx] // $lays[0] // "?") | ascii_upcase
    ' 2>/dev/null || echo "?"
    ;;
esac
