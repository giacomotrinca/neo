// ============================================================
//  NEO — Media.qml · player MPRIS corrente, condiviso da barra e pannello.
// ============================================================
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root
    // NB: Mpris.players è un ObjectModel, non un array JS: serve .values.
    readonly property var player: {
        var ps = Mpris.players.values;
        for (var i = 0; i < ps.length; i++)
            if (ps[i].isPlaying) return ps[i];
        return ps.length > 0 ? ps[0] : null;
    }
    readonly property bool playing: player !== null && player.isPlaying
    readonly property string title: player ? (player.trackTitle || I18n.t("dash.media.unknownTitle")) : ""
    readonly property string artist: player ? (player.trackArtist || "") : ""
    readonly property string art: player ? (player.trackArtUrl || "") : ""

    function toggle() { if (player && player.canTogglePlaying) player.togglePlaying(); }
    function next() { if (player && player.canGoNext) player.next(); }
    function previous() { if (player && player.canGoPrevious) player.previous(); }

    // MPRIS non notifica l'avanzamento: lo rileggiamo a pannello aperto
    Timer {
        interval: 1000
        repeat: true
        running: root.playing && Ui.dashOpen
        onTriggered: root.player.positionChanged()
    }
}
