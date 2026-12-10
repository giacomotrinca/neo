#!/usr/bin/env bash
# NEO — audio_listener.sh · volume e mute del sink di default via wpctl.
# wpctl è il client nativo PipeWire; pactl può fallire su alcune
# configurazioni (pipewire-pulse che chiude la connessione).
# Output: {"vol":42,"muted":"false","kind":"speaker"}
set -u
export LC_ALL=C

emit() {
    local out vol muted node kind
    out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
    if [[ -z "$out" ]]; then
        printf '{"vol":0,"muted":"false","kind":"unknown"}\n'
        return
    fi

    vol=$(awk '{printf "%d", $2 * 100}' <<< "$out")
    muted="false"
    [[ "$out" == *MUTED* ]] && muted="true"

    node=$(wpctl inspect @DEFAULT_AUDIO_SINK@ 2>/dev/null \
           | sed -n 's/.*node\.name = "\(.*\)"/\1/p' | head -n1)
    case "$node" in
        *bluez*|*bluez_*) kind="bt" ;;
        *usb*)            kind="usb" ;;
        *hdmi*)           kind="hdmi" ;;
        *headphone*|*Headphone*) kind="headphones" ;;
        *)                kind="speaker" ;;
    esac

    printf '{"vol":%s,"muted":"%s","kind":"%s"}\n' "$vol" "$muted" "$kind"
}

last=""
while true; do
    cur=$(emit)
    if [[ "$cur" != "$last" ]]; then
        printf '%s\n' "$cur"
        last="$cur"
    fi
    sleep 1
done
