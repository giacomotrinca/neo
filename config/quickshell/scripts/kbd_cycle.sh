#!/usr/bin/env bash
# Cicla preset/colori della tastiera MSI Pulse GL76 (MysticLight MS-1562) via OpenRGB.
# Controller single-zone: mode firmware esposti = Static/Breathing/Flashing/
# Double Flashing/Spectrum Cycle/Smooth Spectrum Cycle/Off.

DEVICE="MSI MysticLight MS-1562"
STATE_FILE="$HOME/.cache/kbd_perkey_state"
NAME_FILE="$HOME/.cache/openrgb_profile"
icon="$HOME/.config/OpenRGB/openrgb.png"

# Formato: MODE:HEX:LABEL  (HEX vuoto per mode senza colore)
PROFILES=(
  "Static:FFB0CC:Pink"
  "Static:88FF88:Green"
  "Static:55DDFF:Cyan"
  "Static:FF8844:Orange"
  "Static:FFFFFF:White"
  "Breathing:FFB0CC:Pink Breathing"
  "Flashing:FFB0CC:Pink Flashing"
  "Smooth Spectrum Cycle::Smooth"
  "Spectrum Cycle::Rainbow"
  "Off::Off"
)

if [[ -f "$STATE_FILE" ]]; then INDEX=$(cat "$STATE_FILE"); else INDEX=-1; fi
NEXT=$(( (INDEX + 1) % ${#PROFILES[@]} ))
IFS=':' read -r MODE HEX LABEL <<< "${PROFILES[$NEXT]}"

if [[ -n "$HEX" ]]; then
  openrgb --noautoconnect -d "$DEVICE" -m "$MODE" -c "$HEX" >/dev/null 2>&1
else
  openrgb --noautoconnect -d "$DEVICE" -m "$MODE" >/dev/null 2>&1
fi

echo "$NEXT"   > "$STATE_FILE"
echo "$LABEL" > "$NAME_FILE"
notify-send -i "$icon" "LED profile: $LABEL" 2>/dev/null
