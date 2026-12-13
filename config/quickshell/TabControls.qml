// ============================================================
//  NEO — TabControls.qml · interruttori, livelli, app e batteria.
// ============================================================
import QtQuick
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.UPower

Column {
    id: root
    spacing: 12

    readonly property bool btOn: Bluetooth.defaultAdapter !== null && Bluetooth.defaultAdapter.enabled

    readonly property var btConnected: Bluetooth.devices.values.filter(d => d.connected)
    property bool outputsOpen: false
    onVisibleChanged: outputsOpen = false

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
            icon: Wifi.icon; label: "Wi-Fi"; expandable: true
            checked: Networking.wifiEnabled
            status: Wifi.ssid !== "" ? Wifi.ssid : root.onOff(checked)
            onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
            onExpanded: Ui.drill("wifi")
        }
        Tile {
            icon: "󰂯"; label: "Bluetooth"; expandable: true
            checked: root.btOn
            status: root.btConnected.length === 1 ? root.btConnected[0].name
                  : root.btConnected.length > 1 ? I18n.t("bt.connectedMany", root.btConnected.length)
                  : root.onOff(checked)
            onToggled: { if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = !root.btOn; }
            onExpanded: Ui.drill("bt")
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

    Row {
        width: parent.width
        spacing: 8
        LevelSlider {
            width: parent.width - (outputs.visible ? outputs.width + parent.spacing : 0)
            icon: Audio.icon
            value: Audio.volume
            muted: Audio.muted
            onMoved: (v) => Audio.setVolume(v)
            onIconClicked: Audio.toggleMute()
        }
        IconBtn {
            id: outputs
            visible: Audio.sinks.length > 1
            width: 44
            height: 44
            iconSize: 18
            icon: root.outputsOpen ? "󰅃" : Audio.nodeIcon(Audio.sink)
            onClicked: root.outputsOpen = !root.outputsOpen
        }
    }

    // ---- uscita audio ----
    Card {
        visible: root.outputsOpen && Audio.sinks.length > 1
        pad: 6
        spacing: 0
        Repeater {
            model: Audio.sinks
            delegate: Rectangle {
                id: out
                required property var modelData
                readonly property bool current: modelData === Audio.sink
                width: parent.width
                height: 40
                radius: Ui.rControl
                color: outMouse.containsMouse ? Ui.fillHover : "transparent"
                Behavior on color { ColorAnimation { duration: Ui.durFast } }
                Glyph { x: 10; width: 20; anchors.verticalCenter: parent.verticalCenter; text: Audio.nodeIcon(out.modelData); color: out.current ? Theme.on_surface : Theme.on_surface_variant }
                Label { x: 42; width: parent.width - 80; anchors.verticalCenter: parent.verticalCenter; text: Audio.label(out.modelData); font.weight: out.current ? 600 : 400; dim: !out.current }
                Glyph { visible: out.current; anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; text: "󰄬"; color: Theme.accent }
                MouseArea {
                    id: outMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Audio.select(out.modelData)
                }
            }
        }
    }

    LevelSlider {
        visible: Sys.backlight !== ""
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

    // ---- energia: batteria e profilo ----
    Card {
        visible: Battery.present || Sys.hasProfiles
        Item {
            visible: Battery.present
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
        Segmented {
            readonly property var profiles: PowerProfiles.hasPerformanceProfile
                ? [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance]
                : [PowerProfile.PowerSaver, PowerProfile.Balanced]
            visible: Sys.hasProfiles
            height: 36
            labels: [I18n.t("profile.saver"), I18n.t("profile.balanced"), I18n.t("profile.performance")].slice(0, profiles.length)
            icons: ["󰌪", "󰗑", "󰓅"]
            current: profiles.indexOf(PowerProfiles.profile)
            onSelected: (i) => PowerProfiles.profile = profiles[i]
        }
    }
}
