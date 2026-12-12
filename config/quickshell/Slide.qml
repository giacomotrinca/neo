// ============================================================
//  NEO — Slide.qml · slider custom (traccia + maniglia + click).
//  `value` è bindabile alla sorgente (es. Sys.volume); emette
//  moved(real) SOLO sul gesto utente (click o trascinamento),
//  mai sui cambi esterni, così non si crea feedback-loop con
//  i comandi wpctl/brightnessctl.
// ============================================================
import QtQuick
import Quickshell

Item {
    id: root
    property real from: 0
    property real to: 100
    property real value: 0
    property color accent: Theme.accent
    property int trackHeight: 6
    property int handleSize: 14
    signal moved(real v)

    implicitWidth: 120
    implicitHeight: 20

    property real _frac: to > from ? (value - from) / (to - from) : 0
    property real _dragFrac: _frac
    property real _eff: mouse.pressed ? _dragFrac : _frac

    function commitFrac(f) {
        f = Math.max(0, Math.min(1, f));
        _dragFrac = f;
        root.moved(root.from + f * (root.to - root.from));
    }

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: root.trackHeight
        radius: root.trackHeight / 2
        color: Ui.glass(Theme.on_surface, 0.14)

        Rectangle {
            width: root._eff * parent.width
            height: parent.height
            radius: parent.radius
            color: root.accent
        }
    }

    Rectangle {
        id: handle
        width: root.handleSize
        height: root.handleSize
        radius: root.handleSize / 2
        anchors.verticalCenter: parent.verticalCenter
        x: root._eff * (track.width - handle.width)
        color: Theme.on_surface
        // la maniglia compare solo quando serve
        scale: mouse.containsMouse || mouse.pressed ? 1 : 0
        Behavior on scale { NumberAnimation { duration: Ui.durFast; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        function fracAt(mx) {
            var w = track.width - handle.width;
            if (w <= 0) return 0;
            return (mx - handle.width / 2) / w;
        }
        onPressed: (m) => { root.commitFrac(mouse.fracAt(m.x)); }
        onPositionChanged: (m) => { if (mouse.pressed) root.commitFrac(mouse.fracAt(m.x)); }
    }
}
