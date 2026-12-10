#!/usr/bin/env bash
# Listener audio in tempo reale per eww.
# Emette JSON ad ogni evento PipeWire/Pulse (cambio volume, mute, default sink,
# collegamento cuffie/BT).
#
# Output: {"vol":42,"muted":false,"kind":"speaker"}
# kind ∈ speaker | headphones | headset | bt | hdmi | usb | unknown

# Re-exec con stdout line-buffered: necessario quando eww legge da pipe.
if [ -z "$_AUDIO_LISTENER_UNBUF" ]; then
    export _AUDIO_LISTENER_UNBUF=1
    exec stdbuf -oL "$0" "$@"
fi

export LC_ALL=C

emit() {
    local sink vol muted port kind
    sink=$(pactl get-default-sink 2>/dev/null)
    [ -z "$sink" ] && { printf '{"vol":0,"muted":false,"kind":"unknown"}\n'; return; }

    # Volume (prende la prima percentuale)
    vol=$(pactl get-sink-volume "$sink" 2>/dev/null \
          | sed -n 's/.*\/ *\([0-9]\+\)% \/.*/\1/p' | head -n1)
    [ -z "$vol" ] && vol=$(pactl get-sink-volume "$sink" 2>/dev/null \
          | grep -oE '[0-9]+%' | head -n1 | tr -d '%')
    [ -z "$vol" ] && vol=0

    # Mute
    muted=$(pactl get-sink-mute "$sink" 2>/dev/null | awk '{print $2}')
    [ "$muted" = "yes" ] && muted="true" || muted="false"

    # Active port del sink corrente
    port=$(pactl list sinks 2>/dev/null | awk -v s="$sink" '
        /^Sink #/        { in_sink=0 }
        $1=="Name:"      { in_sink=($2==s) }
        in_sink && /Active Port:/ { print $3; exit }')

    # Classifica kind
    case "$sink" in
        *bluez*|bluez_*) kind="bt" ;;
        *usb*)           kind="usb" ;;
        *)
            case "$port" in
                *eadphone*|*EADPHONE*) kind="headphones" ;;
                *eadset*|*EADSET*)     kind="headset" ;;
                *hdmi*|*HDMI*)         kind="hdmi" ;;
                *peaker*|*PEAKER*)     kind="speaker" ;;
                *)                     kind="speaker" ;;
            esac ;;
    esac

    printf '{"vol":%s,"muted":"%s","kind":"%s"}\n' "$vol" "$muted" "$kind"
}

emit
pactl subscribe 2>/dev/null | while IFS= read -r ev; do
    case "$ev" in
        *" sink"*|*" server"*|*" card"*) emit ;;
    esac
done
