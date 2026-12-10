#!/usr/bin/env bash
# NEO — rigenera gli screenshot della README.
# Richiede NEO installato in ~/.config e una sessione Hyprland.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$REPO_DIR/docs/screenshots"
LAUNCH="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/launch.sh"

for cmd in grim jq hyprctl qs; do
    command -v "$cmd" >/dev/null || { echo "missing: $cmd" >&2; exit 1; }
done

mkdir -p "$OUT"

grim_retry() {
    local i
    for i in 1 2 3 4 5; do
        if grim "$@"; then return 0; fi
        sleep 0.3
    done
    return 1
}

restart_shell() {
    ( cd "$(dirname "$LAUNCH")" && NEO_LANG=en NEO_PREVIEW=1 "$LAUNCH" )
    sleep 2.5
}

monitor_geom() {
    hyprctl monitors -j | jq -r '.[0] | "\(.name) \(.width) \(.height)"'
}

panel_geom() {
    local monitor
    monitor=$(monitor_geom | cut -d' ' -f1)
    hyprctl layers -j | jq -r --arg m "$monitor" '
        .[$m].levels | to_entries[] | .value[]
        | select(.namespace == "quickshell" and .h > 100)
        | "\(.x) \(.y) \(.w) \(.h)"' | tail -1
}

shot_panel() {
    local name="$1" geom x y w h
    sleep 0.6
    geom=$(panel_geom)
    if [[ -z "$geom" ]]; then
        echo "no panel on screen for $name" >&2
        return 1
    fi
    read -r x y w h <<< "$geom"
    if [[ "$name" == "calendar" ]]; then
        x=$(( (SW - 300) / 2 ))
        w=300
    fi
    grim_retry -g "$((x - 8)),$((y - 8)) $((w + 16))x$((h + 16))" "$OUT/$name.png"
    echo "✓ $name.png"
}

close_all() { qs ipc call cc close >/dev/null 2>&1 || true; }
move_cursor() { hyprctl dispatch "hl.dsp.cursor.move({ x = $1, y = $2 })" >/dev/null 2>&1 || true; }

# ---- stato da ripristinare ----
ORIG_WS=$(hyprctl activeworkspace -j | jq -r '.id')
VOL_LINE=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || true)
OLD_VOL=50
OLD_MUTED=0
if [[ -n "$VOL_LINE" ]]; then
    OLD_VOL=$(awk '{printf "%d", $2 * 100}' <<< "$VOL_LINE")
    grep -q MUTED <<< "$VOL_LINE" && OLD_MUTED=1
fi

restore() {
    close_all
    hyprctl dispatch "hl.dsp.focus({ workspace = $ORIG_WS })" >/dev/null 2>&1 || true
    if [[ -n "$VOL_LINE" ]]; then
        wpctl set-volume @DEFAULT_AUDIO_SINK@ "${OLD_VOL}%" >/dev/null 2>&1 || true
        wpctl set-mute @DEFAULT_AUDIO_SINK@ "$OLD_MUTED" >/dev/null 2>&1 || true
    fi
    ( cd "$(dirname "$LAUNCH")" && "$LAUNCH" ) >/dev/null 2>&1 || true
}
trap restore EXIT

hyprctl dispatch "hl.dsp.focus({ workspace = 10 })" >/dev/null
sleep 0.5
restart_shell
move_cursor 500 500

# volume leggibile negli screenshot
if [[ -n "$VOL_LINE" ]]; then
    wpctl set-volume @DEFAULT_AUDIO_SINK@ "35%" >/dev/null 2>&1 || true
    wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 >/dev/null 2>&1 || true
    sleep 0.8
fi

read -r _ SW SH <<< "$(monitor_geom)"

# barra
grim_retry -g "0,0 ${SW}x48" "$OUT/bar.png"
echo "✓ bar.png"

# dashboard: controlli e sistema
qs ipc call cc tab 0 >/dev/null; shot_panel dashboard-controls
qs ipc call cc tab 2 >/dev/null; shot_panel dashboard-system
close_all

# pannelli
qs ipc call cc toggleWifi >/dev/null; sleep 1.8; shot_panel wifi
qs ipc call cc toggleWifi >/dev/null; sleep 0.2
qs ipc call cc toggleBluetooth >/dev/null; shot_panel bluetooth
qs ipc call cc toggleBluetooth >/dev/null; sleep 0.2
qs ipc call cc toggleCal >/dev/null; shot_panel calendar
qs ipc call cc toggleCal >/dev/null; sleep 0.2
qs ipc call cc togglePower >/dev/null; shot_panel power
qs ipc call cc togglePower >/dev/null; sleep 0.2

# hero full desktop, senza cursore e senza la scritta in fondo al wallpaper
move_cursor 10 $((SH - 10))
qs ipc call cc tab 0 >/dev/null
sleep 1
grim_retry "$OUT/.preview-full.png"
if command -v magick >/dev/null; then
    magick "$OUT/.preview-full.png" -crop "${SW}x$((SH - 180))+0+0" +repage \
        -resize 1600x -quality 92 -strip "$OUT/preview.webp"
    rm -f "$OUT/.preview-full.png"
else
    mv "$OUT/.preview-full.png" "$OUT/preview.png"
fi
echo "✓ preview"

# compressione lossless del resto
if command -v magick >/dev/null; then
    for f in "$OUT"/*.png; do
        [[ "$f" == "$OUT/preview.png" || "$f" == "$OUT/preview.webp" ]] && continue
        magick "$f" -strip "$f"
    done
fi

echo "done: $OUT"
