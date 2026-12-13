// ============================================================
//  NEO — Audio.qml · uscita e microfono di default via PipeWire.
//  Reattivo: nessun polling, i tasti volume si vedono subito.
// ============================================================
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)

    readonly property bool ready: sink !== null && sink.ready && sink.audio !== null
    readonly property int volume: ready ? Math.min(100, Math.round(sink.audio.volume * 100)) : 0
    readonly property bool muted: ready && sink.audio.muted

    readonly property bool micReady: source !== null && source.ready && source.audio !== null
    readonly property bool micMuted: micReady && source.audio.muted

    readonly property string icon: {
        if (muted) return "󰖁";
        if (volume >= 66) return "󰕾";
        if (volume >= 33) return "󰖀";
        return "󰕿";
    }

    // i valori di un nodo arrivano solo se il nodo è tracciato
    PwObjectTracker { objects: [root.sink, root.source].filter(n => n) }

    function setVolume(v) {
        if (!ready) return;
        Ui.quietOsd();
        var next = Math.max(0, Math.min(100, Math.round(v)));
        // alzare il volume da muto riattiva l'audio
        if (muted && next > volume) sink.audio.muted = false;
        sink.audio.volume = next / 100;
    }
    function toggleMute() {
        if (!ready) return;
        Ui.quietOsd();
        sink.audio.muted = !sink.audio.muted;
    }
    function select(node) { Pipewire.preferredDefaultAudioSink = node; }

    function label(node) { return node ? (node.nickname || node.description || node.name) : ""; }
    function nodeIcon(node) {
        var n = node ? (node.name + " " + node.nickname).toLowerCase() : "";
        if (n.indexOf("bluez") >= 0 || n.indexOf("headphone") >= 0 || n.indexOf("headset") >= 0) return "󰋋";
        if (n.indexOf("hdmi") >= 0) return "󰍹";
        return "󰓃";
    }
}
