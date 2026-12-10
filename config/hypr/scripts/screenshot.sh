#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"
FILE="screenshot_$(date '+%Y-%m-%d_%H-%M-%S').png"
PATH="$DIR/$FILE"

case "${1:-}" in
    --output)
        grim "$PATH"
        ;;
    --area)
        grim -g "$(slurp)" "$PATH"
        ;;
    --window)
        grim -g "$(hyprctl -j activewindow | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')" "$PATH"
        ;;
    *)
        echo "Usage: $0 {--output|--area|--window}"
        exit 1
        ;;
esac

wl-copy < "$PATH"
notify-send "Screenshot" "$FILE salvato e copiato negli appunti"
