// ============================================================
//  NEO — Osd.qml · riscontro per i tasti volume, microfono e luminosità.
//  Tace se il cambio arriva dalla shell, dove il valore si vede già.
// ============================================================
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

PanelWindow {
    id: win
    property string kind: "volume"
    property bool shown: false
    property double quietUntil: Date.now() + 2000   // i valori iniziali non sono eventi

    readonly property bool off: kind === "volume" ? Audio.muted : (kind === "mic" && Audio.micMuted)
    readonly property int level: kind === "volume" ? Audio.volume : Sys.brightness
    readonly property string icon: kind === "volume" ? Audio.icon
                                 : kind === "mic" ? (Audio.micMuted ? "󰍭" : "󰍬")
                                 : "󰃠"

    function hush() { quietUntil = Date.now() + 800; }
    // rimandato: un cambio di uscita audio arriva insieme al nuovo volume
    function show(what) { Qt.callLater(win.present, what); }
    function present(what) {
        if (Date.now() < Math.max(quietUntil, Ui.osdQuietUntil) || Ui.dashOpen) return;
        if (!shown) screen = Ui.focusedScreen();
        kind = what;
        shown = true;
        hide.restart();
    }

    visible: shown
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "neo-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    mask: Region {}
    anchors.bottom: true
    margins.bottom: 64
    implicitWidth: kind === "mic" ? Math.ceil(micLabel.implicitWidth) + 68 : 264
    implicitHeight: 48

    Timer { id: hide; interval: 1400; onTriggered: win.shown = false }
    Connections {
        target: Audio
        function onSinkChanged() { win.hush(); }
        function onSourceChanged() { win.hush(); }
        function onReadyChanged() { win.hush(); }
        function onMicReadyChanged() { win.hush(); }
        function onVolumeChanged() { win.show("volume"); }
        function onMutedChanged() { win.show("volume"); }
        function onMicMutedChanged() { win.show("mic"); }
    }
    Connections {
        target: Sys
        function onBrightnessChanged() { win.show("brightness"); }
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Ui.glass(Theme.surface, 0.92)
        border.width: 1
        border.color: Ui.hairline

        Glyph {
            id: glyph
            x: 18
            width: 20
            anchors.verticalCenter: parent.verticalCenter
            text: win.icon
            font.pixelSize: 18
            color: win.off ? Theme.warning : Theme.on_surface
        }
        Label {
            id: micLabel
            visible: win.kind === "mic"
            anchors.left: glyph.right
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t(Audio.micMuted ? "osd.micOff" : "osd.micOn")
            font.weight: 600
        }
        Rectangle {
            visible: win.kind !== "mic"
            anchors.left: glyph.right
            anchors.leftMargin: 14
            anchors.right: value.left
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            height: 6
            radius: 3
            color: Ui.glass(Theme.on_surface, 0.14)
            Rectangle {
                width: parent.width * win.level / 100
                height: parent.height
                radius: 3
                color: win.off ? Ui.glass(Theme.on_surface, 0.35) : Theme.on_surface
                Behavior on width { NumberAnimation { duration: Ui.durFast; easing.type: Easing.OutCubic } }
            }
        }
        Label {
            id: value
            visible: win.kind !== "mic"
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            width: 38
            horizontalAlignment: Text.AlignRight
            text: win.level + "%"
            font.weight: 600
            dim: win.off
        }
    }
}
