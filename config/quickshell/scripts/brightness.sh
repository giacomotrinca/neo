#!/usr/bin/env bash
# EWW brightness: outputs 0-100, or sets value if --inc/--dec
BRIGHTNESSCTL=$(command -v brightnessctl)
STEP=5

if [ -z "$BRIGHTNESSCTL" ]; then
    echo 0
    exit 0
fi

case "$1" in
  --inc)
    $BRIGHTNESSCTL set +${STEP}% >/dev/null 2>&1
    ;;
  --dec)
    $BRIGHTNESSCTL set ${STEP}%- >/dev/null 2>&1
    ;;
  --set)
    # --set <val> (0-100)
    val="$2"
    if [[ "$val" =~ ^[0-9]+$ ]] && [ "$val" -ge 0 ] && [ "$val" -le 100 ]; then
      max=$($BRIGHTNESSCTL max 2>/dev/null)
      setval=$((max * val / 100))
      $BRIGHTNESSCTL set $setval >/dev/null 2>&1
    fi
    ;;
esac

# Output current brightness (0-100)
info=$($BRIGHTNESSCTL -m 2>/dev/null | head -n1)
if [ -n "$info" ]; then
  IFS=',' read -r -a parts <<< "$info"
  # formato: device,class,current,percent%,max  -> il percent è il 4° campo
  percent_field=${parts[3]}
  percent_field=${percent_field%%%}
  if [ -n "$percent_field" ] && [ "$percent_field" -eq "$percent_field" ] 2>/dev/null; then
    echo "$percent_field"
    exit 0
  fi
fi
# fallback
cur=$($BRIGHTNESSCTL get 2>/dev/null)
max=$($BRIGHTNESSCTL max 2>/dev/null)
if [ -n "$cur" ] && [ -n "$max" ] && [ "$max" -ne 0 ]; then
  awk -v cur="$cur" -v mx="$max" 'BEGIN { printf "%d", (cur / mx) * 100 }'
else
  echo 0
fi
