// ============================================================
//  NEO — TabControls.qml · interruttori, livelli, app e batteria.
// ============================================================
import QtQuick
import Quickshell.Networking
import Quickshell.Bluetooth

Column {
    id: root
    spacing: 12

    readonly property bool btOn: Bluetooth.defaultAdapter !== null && Bluetooth.defaultAdapter.enabled

    function onOff(v) { return I18n.t(v ? "common.on" : "common.off"); }

    // Tutta la tessera è cliccabile. Con `expandable` la freccia apre il pannello.
    component Tile: Rectangle {
        id: tile
        property string icon: ""
        property string label: ""
        property string status: ""
        property bool checked: false
        property bool expandable: false
        signal toggled()
        signal expanded()

        width: (parent.width - parent.spacing) / 2
        height: 64
        radius: Ui.rCard + 4
        color: tileMouse.containsMouse ? Ui.fillHover : Ui.fill
        Behavior on color { ColorAnimation { duration: Ui.durFast } }

        MouseArea {
            id: tileMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.toggled()
        }
        Rectangle {
            id: badge
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 40
            height: 40
            radius: tile.checked ? 14 : 20
            color: tile.checked ? Theme.accent : Ui.glass(Theme.on_surface, 0.10)
            Behavior on radius { NumberAnimation { duration: Ui.durMove; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: Ui.durFast } }
            Glyph {
                anchors.centerIn: parent
                text: tile.icon
                font.pixelSize: 18
                color: tile.checked ? Theme.on_accent : Theme.on_surface
            }
        }
        Column {
            anchors.left: badge.right
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: tile.expandable ? 32 : 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Label { width: parent.width; text: tile.label; font.weight: 600 }
            Label { width: parent.width; text: tile.status; font.pixelSize: 11; dim: true }
        }
        IconBtn {
            visible: tile.expandable
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 26
            height: 40
            filled: false
            icon: "󰅂"
            onClicked: tile.expanded()
        }
    }

    Grid {
        width: parent.width
        columns: 2
        spacing: 8
        Tile {
            icon: "󰤨"; label: "Wi-Fi"; expandable: true
            checked: Networking.wifiEnabled
            status: root.onOff(checked)
            onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
            onExpanded: Ui.toggleWifi()
        }
        Tile {
            icon: "󰂯"; label: "Bluetooth"; expandable: true
            checked: root.btOn
            status: root.onOff(checked)
            onToggled: { if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = !root.btOn; }
            onExpanded: Ui.toggleBt()
        }
        Tile {
            icon: "󰂛"; label: I18n.t("dash.dnd")
            checked: Sys.dnd
            status: root.onOff(checked)
            onToggled: Sys.setDnd(!Sys.dnd)
        }
        Tile {
            icon: "󰅶"; label: I18n.t("dash.caffeine")
            checked: Sys.caffeine
            status: root.onOff(checked)
            onToggled: Sys.toggleCaffeine()
        }
    }

    LevelSlider {
        icon: Sys.muted ? "󰝟" : "󰕾"
        value: Sys.volume
        muted: Sys.muted
        onMoved: (v) => Sys.setVolume(v)
        onIconClicked: Sys.toggleMute()
    }
    LevelSlider {
        icon: "󰃠"
        value: Sys.brightness
        onMoved: (v) => Sys.setBrightness(v)
    }

    // ---- app rapide (quickapps.json) ----
    Card {
        pad: 8
        Grid {
            id: apps
            width: parent.width
            columns: Math.max(1, Math.min(6, Sys.quickApps.length))
            Repeater {
                model: Sys.quickApps
                delegate: Rectangle {
                    id: app
                    required property var modelData
                    width: apps.width / apps.columns
                    height: 58
                    radius: Ui.rControl
                    color: appMouse.containsMouse ? Ui.fillHover : "transparent"
                    Behavior on color { ColorAnimation { duration: Ui.durFast } }
                    Column {
                        anchors.centerIn: parent
                        spacing: 5
                        Glyph {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: app.modelData[0]
                            font.pixelSize: 20
                            color: Theme.on_surface
                        }
                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: Math.min(implicitWidth, app.width - 4)
                            text: app.modelData[1]
                            font.pixelSize: 10
                            dim: true
                        }
                    }
                    MouseArea {
                        id: appMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { Ui.closeAll(); Ui.exec(app.modelData[2]); }
                    }
                }
            }
        }
    }

    // ---- batteria ----
    Card {
        visible: Battery.present
        Item {
            width: parent.width
            height: 36
            Glyph {
                id: batGlyph
                anchors.verticalCenter: parent.verticalCenter
                text: Battery.icon
                font.pixelSize: 20
                color: Battery.low ? Theme.danger : Theme.on_surface
            }
            Column {
                anchors.left: batGlyph.right
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1
                Label { text: Battery.pct + "%"; font.pixelSize: 15; font.weight: 600 }
                Label {
                    text: Battery.time !== "" ? Battery.status + " · " + Battery.time : Battery.status
                    font.pixelSize: 11
                    dim: true
                }
            }
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 18
                Repeater {
                    model: [[I18n.t("dash.battery.power"), Battery.power],
                            [I18n.t("dash.battery.health"), Battery.health]]
                    delegate: Column {
                        required property var modelData
                        spacing: 1
                        Label { anchors.right: parent.right; text: modelData[1]; font.weight: 600 }
                        Label { anchors.right: parent.right; text: modelData[0]; font.pixelSize: 11; dim: true }
                    }
                }
            }
        }
    }
}
