// ============================================================
//  NEO — TabMedia.qml · copertina, avanzamento, comandi e spettro.
// ============================================================
import QtQuick
import Quickshell.Widgets

Column {
    id: root
    spacing: 12

    readonly property var player: Media.player
    readonly property bool spectrum: (Sys.cava || []).some(v => v > 3)

    function fmtTime(s) {
        if (!isFinite(s) || s < 0) s = 0;
        var sec = Math.floor(s % 60);
        return Math.floor(s / 60) + ":" + (sec < 10 ? "0" : "") + sec;
    }

    Card {
        visible: root.player !== null
        spacing: 14

        Row {
            width: parent.width
            spacing: 14
            ClippingRectangle {
                width: 84
                height: 84
                radius: 14
                color: Ui.fill
                Glyph {
                    anchors.centerIn: parent
                    text: "󰝚"
                    font.pixelSize: 28
                }
                Image {
                    anchors.fill: parent
                    source: Media.art
                    sourceSize: Qt.size(256, 256)
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                }
            }
            Column {
                width: parent.width - 98
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                Label { width: parent.width; text: root.player ? root.player.identity : ""; font.pixelSize: 11; dim: true }
                Label {
                    width: parent.width
                    text: Media.title
                    font.pixelSize: 15
                    font.weight: 600
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                }
                Label { width: parent.width; text: Media.artist !== "" ? Media.artist : I18n.t("dash.media.unknownArtist"); dim: true }
            }
        }

        Column {
            width: parent.width
            spacing: 2
            Slide {
                width: parent.width
                to: root.player ? Math.max(1, root.player.length) : 1
                value: root.player ? root.player.position : 0
                onMoved: (v) => { if (root.player && root.player.canSeek) root.player.position = v; }
            }
            Item {
                width: parent.width
                height: 14
                Label { text: root.fmtTime(root.player ? root.player.position : 0); font.pixelSize: 11; dim: true }
                Label { anchors.right: parent.right; text: root.fmtTime(root.player ? root.player.length : 0); font.pixelSize: 11; dim: true }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 14
            IconBtn {
                anchors.verticalCenter: parent.verticalCenter
                width: 40; height: 40; iconSize: 20; filled: false; icon: "󰒮"
                enabled: root.player !== null && root.player.canGoPrevious
                onClicked: Media.previous()
            }
            IconBtn {
                width: 52; height: 52; iconSize: 24; primary: true
                icon: Media.playing ? "󰏤" : "󰐊"
                onClicked: Media.toggle()
            }
            IconBtn {
                anchors.verticalCenter: parent.verticalCenter
                width: 40; height: 40; iconSize: 20; filled: false; icon: "󰒭"
                enabled: root.player !== null && root.player.canGoNext
                onClicked: Media.next()
            }
        }
    }

    EmptyState {
        visible: root.player === null
        icon: "󰝚"
        text: I18n.t("dash.media.empty")
    }

    Card {
        visible: root.spectrum
        Item {
            id: bars
            readonly property int count: Math.max(0, Math.min((Sys.cava || []).length, Math.floor((width + 3) / 7)))
            width: parent.width
            height: 48
            Repeater {
                model: bars.count
                delegate: Rectangle {
                    required property int index
                    readonly property real slot: (bars.width + 3) / bars.count
                    x: index * slot
                    width: slot - 3
                    height: Math.max(width, (Sys.cava[index] || 0) * 0.48)
                    radius: width / 2
                    anchors.bottom: parent.bottom
                    color: Theme.accent
                }
            }
        }
    }
}
