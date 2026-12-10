// ============================================================
//  NEO — Dashboard.qml · control center a schede.
//  Grafite, un solo accent (rosso), cifre in mono.
// ============================================================
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.Mpris
import Quickshell.Services.UPower
import QtQuick.Layouts

PanelWindow {
    id: win
    visible: Ui.dashOpen
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    anchors.top: true
    anchors.right: true
    margins.top: 52
    margins.right: 12

    implicitWidth: 400
    implicitHeight: surface.implicitHeight

    // ---- helper ----
    function player() {
        if (!Mpris.players || Mpris.players.length === 0) return null;
        for (var i = 0; i < Mpris.players.length; i++) {
            if (Mpris.players[i] && Mpris.players[i].isPlaying) return Mpris.players[i];
        }
        return Mpris.players[0] || null;
    }
    function btEnabled() {
        return Bluetooth.defaultAdapter ? Bluetooth.defaultAdapter.enabled : false;
    }
    function setBt(next) {
        if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = next;
    }
    function fmtTime(s) {
        if (!isFinite(s) || s < 0) s = 0;
        var m = Math.floor(s / 60);
        var sec = Math.floor(s % 60);
        return m + ":" + (sec < 10 ? "0" : "") + sec;
    }
    function fmtRate(b) {
        if (b >= 1048576) return (b / 1048576).toFixed(1) + "M";
        if (b >= 1024) return Math.round(b / 1024) + "K";
        return b + "B";
    }
    function fmtTemp(v) {
        var n = parseFloat(v);
        return isFinite(n) ? Math.round(n) + "°" : "—";
    }
    function tempLabel(v) {
        var n = parseInt(v) || 0;
        return n > 0 ? n + "°" : "—";
    }
    function cpuHot() {
        return (parseInt(Sys.cpuTemp) || 0) >= 80;
    }
    function batPct() {
        return UPower.displayDevice ? Math.round(UPower.displayDevice.percentage * 100) : 0;
    }
    function batIcon() {
        var st = UPower.displayDevice ? UPower.displayDevice.state : 0;
        var pct = batPct();
        if (st === UPowerDeviceState.Charging) return "󰂅";
        if (st === UPowerDeviceState.FullyCharged) return "󰁹";
        if (pct >= 75) return "󰂂";
        if (pct >= 50) return "󰁿";
        if (pct >= 25) return "󰁽";
        return "󰁻";
    }
    function batLow() {
        var st = UPower.displayDevice ? UPower.displayDevice.state : 0;
        if (st === UPowerDeviceState.Charging || st === UPowerDeviceState.FullyCharged) return false;
        return batPct() <= 20;
    }
    function batStatus() {
        var st = UPower.displayDevice ? UPower.displayDevice.state : 0;
        if (st === UPowerDeviceState.Charging) return I18n.t("battery.charging");
        if (st === UPowerDeviceState.FullyCharged) return I18n.t("battery.full");
        if (st === UPowerDeviceState.Discharging) return I18n.t("battery.discharging");
        if (st === UPowerDeviceState.Empty) return I18n.t("battery.empty");
        if (st === UPowerDeviceState.PendingCharge || st === UPowerDeviceState.PendingDischarge) return I18n.t("battery.pending");
        return I18n.t("battery.battery");
    }
    function batTime() {
        if (!UPower.displayDevice) return "";
        var st = UPower.displayDevice.state;
        var t = (st === UPowerDeviceState.Charging) ? UPower.displayDevice.timeToFull : UPower.displayDevice.timeToEmpty;
        if (!isFinite(t) || t <= 0) return "";
        var h = Math.floor(t / 3600);
        var m = Math.floor((t % 3600) / 60);
        var dur = (h > 0 ? h + "h " : "") + m + "m";
        return I18n.t(st === UPowerDeviceState.Charging ? "battery.timeToFull" : "battery.timeLeft", dur);
    }
    function batDevice() {
        var devs = UPower.devices ? UPower.devices.values : null;
        if (devs && devs.length > 0) {
            for (var i = 0; i < devs.length; i++) {
                var d = devs[i];
                if (d && d.isLaptopBattery) return d;
            }
        }
        return UPower.displayDevice;
    }
    function batHealth() {
        var d = batDevice();
        if (!d || !d.healthSupported) return "—";
        return Math.round(d.healthPercentage) + "%";
    }
    function batCapacity() {
        var d = batDevice();
        if (!d) return "—";
        var c = d.energyCapacity;
        if (!isFinite(c) || c <= 0) return "—";
        return (Math.round(c * 10) / 10) + " Wh";
    }
    function batPower() {
        var d = batDevice();
        if (!d) return "—";
        var w = d.changeRate;
        if (!isFinite(w)) return "—";
        var v = Math.abs(w);
        if (v < 0.1) return "0 W";
        return (Math.round(v * 10) / 10) + " W";
    }
    function hasMsiEc() {
        return Sys.shiftMode !== "unknown" && Sys.shiftMode !== "n/a" && Sys.shiftMode !== "…";
    }
    function notifLabel() {
        if (Sys.notifCount === 0) return I18n.t("dash.notif.none");
        return Sys.notifCount === 1 ? I18n.t("dash.notif.one") : I18n.t("dash.notif.many", Sys.notifCount);
    }
    function cavaActive() {
        var a = Sys.cava || [];
        for (var i = 0; i < a.length; i++) {
            if ((a[i] || 0) > 3) return true;
        }
        return false;
    }

    // ---- componenti ----
    component Section: Text {
        text: ""
        font.family: Ui.sans
        font.pixelSize: 12
        font.weight: 500
        color: Theme.on_surface_variant
    }

    component Card: Rectangle {
        id: card
        radius: Ui.rCard
        color: Theme.surface
        border.color: Ui.glass(Theme.on_surface, 0.08)
        border.width: 1
        width: parent.width
        height: inner.implicitHeight + 32
        implicitHeight: inner.implicitHeight + 32
        default property alias content: inner.data

        Column {
            id: inner
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12
        }
    }

    component Divider: Rectangle {
        width: parent.width
        height: 1
        color: Ui.glass(Theme.on_surface, 0.08)
    }

    component TabBtn: Rectangle {
        id: root
        property string label: ""
        property bool active: false
        signal clicked()
        width: (parent.width - 12) / 4
        height: 32
        radius: 8
        color: root.active ? Ui.glass(Theme.surface_bright, 0.85)
             : (hover.containsMouse ? Ui.glass(Theme.on_surface, 0.05) : "transparent")
        Behavior on color { ColorAnimation { duration: Ui.durFast } }

        MouseArea {
            id: hover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
        Text {
            anchors.centerIn: parent
            text: root.label
            font.family: Ui.sans
            font.pixelSize: 12
            font.weight: root.active ? 500 : 400
            color: root.active ? Theme.on_surface : Theme.on_surface_variant
        }
        Tick {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 4
            visible: root.active
        }
    }

    component ToggleTile: Rectangle {
        id: root
        property string icon: ""
        property string label: ""
        property string status: ""
        property bool checked: false
        property color accent: Theme.accent
        signal toggled(bool next)
        width: (parent.width - 8) / 2
        height: 56
        radius: 10
        color: Theme.surface
        border.color: Ui.glass(Theme.on_surface, 0.08)
        border.width: 1

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            font.family: Ui.mono
            font.pixelSize: 16
            color: Theme.on_surface_variant
            visible: root.icon !== ""
        }
        Column {
            anchors.left: parent.left
            anchors.leftMargin: root.icon !== "" ? 42 : 16
            anchors.right: root_toggle.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Text {
                text: root.label
                font.family: Ui.sans
                font.pixelSize: 12
                color: Theme.on_surface
                elide: Text.ElideRight
                width: parent.width
            }
            Text {
                text: root.status
                font.family: Ui.sans
                font.pixelSize: 11
                color: Theme.on_surface_variant
                elide: Text.ElideRight
                width: parent.width
            }
        }
        Toggle {
            id: root_toggle
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            checked: root.checked
            accent: root.accent
            onToggled: (next) => root.toggled(next)
        }
    }

    component Stat: Column {
        id: root
        property string label: ""
        property string value: ""
        width: (parent.width - 16) / 3
        spacing: 2
        Text {
            text: root.label
            font.family: Ui.sans
            font.pixelSize: 11
            color: Theme.on_surface_variant
        }
        Text {
            text: root.value
            font.family: Ui.mono
            font.pixelSize: 13
            color: Theme.on_surface
            elide: Text.ElideRight
            width: parent.width
        }
    }

    component PerfRow: Item {
        id: root
        property string label: ""
        property string pct: "0"
        property string meta: ""
        property bool hot: false
        property color fill: Ui.glass(Theme.on_surface, 0.40)
        width: parent.width
        height: 24

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            width: 52
            font.family: Ui.sans
            font.pixelSize: 12
            color: Theme.on_surface
            elide: Text.ElideRight
        }
        Rectangle {
            id: track
            anchors.left: parent.left
            anchors.leftMargin: 60
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 60 - 78
            height: 6
            radius: 3
            color: Theme.surface_bright
            Rectangle {
                width: track.width * Math.min(100, Math.max(0, parseInt(root.pct) || 0)) / 100
                height: parent.height
                radius: parent.radius
                color: root.fill
            }
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 44
            anchors.verticalCenter: parent.verticalCenter
            width: 34
            horizontalAlignment: Text.AlignRight
            text: (parseInt(root.pct) || 0) + "%"
            font.family: Ui.mono
            font.pixelSize: 12
            color: Theme.on_surface
        }
        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 40
            horizontalAlignment: Text.AlignRight
            text: root.meta
            font.family: Ui.mono
            font.pixelSize: 11
            color: root.hot ? Theme.accent : Theme.on_surface_variant
            elide: Text.ElideRight
        }
    }

    component ToolBtn: Rectangle {
        id: root
        property string icon: ""
        property string label: ""
        signal clicked()
        width: (parent.width - 16) / 3
        height: 52
        radius: 10
        color: hover.containsMouse ? Ui.glass(Theme.surface_bright, 0.7) : Theme.surface
        border.color: Ui.glass(Theme.on_surface, 0.08)
        border.width: 1
        Behavior on color { ColorAnimation { duration: Ui.durFast } }

        MouseArea {
            id: hover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
        Column {
            anchors.centerIn: parent
            spacing: 4
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.icon
                font.family: Ui.mono
                font.pixelSize: 16
                color: hover.containsMouse ? Theme.on_surface : Theme.on_surface_variant
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.label
                width: root.width - 16
                horizontalAlignment: Text.AlignHCenter
                font.family: Ui.sans
                font.pixelSize: 11
                color: Theme.on_surface
                elide: Text.ElideRight
            }
        }
    }

    component PowerBtn: Rectangle {
        id: root
        property string icon: ""
        property string label: ""
        property bool danger: false
        signal clicked()
        width: (parent.width - 24) / 4
        height: 48
        radius: 10
        color: hover.containsMouse ? Ui.glass(Theme.surface_bright, 0.7) : Theme.surface
        border.color: Ui.glass(Theme.on_surface, 0.08)
        border.width: 1
        Behavior on color { ColorAnimation { duration: Ui.durFast } }

        MouseArea {
            id: hover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
        Column {
            anchors.centerIn: parent
            spacing: 4
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.icon
                font.family: Ui.mono
                font.pixelSize: 16
                color: hover.containsMouse && root.danger ? Theme.accent : Theme.on_surface_variant
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.label
                font.family: Ui.sans
                font.pixelSize: 11
                color: hover.containsMouse && root.danger ? Theme.accent : Theme.on_surface
            }
        }
    }

    component MediaBtn: Rectangle {
        id: root
        property string icon: ""
        signal clicked()
        width: 32
        height: 32
        radius: 8
        color: hover.containsMouse ? Ui.glass(Theme.surface_bright, 0.7) : "transparent"
        MouseArea {
            id: hover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
        Text {
            anchors.centerIn: parent
            text: root.icon
            font.family: Ui.mono
            font.pixelSize: 16
            color: Theme.on_surface
        }
    }

    component InfoRow: Item {
        id: root
        property string label: ""
        property string value: ""
        width: parent.width
        height: 18
        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            width: 60
            font.family: Ui.sans
            font.pixelSize: 11
            color: Theme.on_surface_variant
        }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 64
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: root.value
            font.family: Ui.mono
            font.pixelSize: 11
            color: Theme.on_surface_variant
            elide: Text.ElideRight
        }
    }

    // ================= CONTENUTO =================
    Surface {
        id: surface
        width: win.implicitWidth
        height: win.implicitHeight
        y: win.visible ? 0 : -6
        opacity: win.visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Ui.durPanel; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: Ui.durPanel; easing.type: Easing.OutCubic } }

        // ---- HEADER ----
        Item {
            width: parent.width
            height: 48

            Column {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Text {
                    text: "NEO"
                    font.family: Ui.sans
                    font.pixelSize: 16
                    font.weight: 600
                    color: Theme.on_surface
                }
                Text {
                    text: Ui.preview ? "neo" : Sys.host
                    font.family: Ui.sans
                    font.pixelSize: 11
                    color: Theme.on_surface_variant
                }
            }
            Column {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Text {
                    text: Sys.time
                    anchors.right: parent.right
                    font.family: Ui.mono
                    font.pixelSize: 22
                    font.weight: 500
                    color: Theme.on_surface
                }
                Text {
                    text: Sys.date + " · " + I18n.uptime(Sys.uptimeSec)
                    anchors.right: parent.right
                    font.family: Ui.sans
                    font.pixelSize: 11
                    color: Theme.on_surface_variant
                }
            }
        }

        // ---- SCHEDE ----
        Row {
            width: parent.width
            spacing: 4
            TabBtn { label: I18n.t("dash.tab.controls"); active: Ui.dashTab === 0; onClicked: Ui.dashTab = 0 }
            TabBtn { label: I18n.t("dash.tab.media"); active: Ui.dashTab === 1; onClicked: Ui.dashTab = 1 }
            TabBtn { label: I18n.t("dash.tab.system"); active: Ui.dashTab === 2; onClicked: Ui.dashTab = 2 }
            TabBtn { label: I18n.t("dash.tab.notifications"); active: Ui.dashTab === 3; onClicked: Ui.dashTab = 3 }
        }

        // ---- CONTENUTO ----
        Flickable {
            id: flick
            width: parent.width
            height: Math.min(contentCol.implicitHeight, 552)
            contentWidth: width
            contentHeight: contentCol.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: contentCol
                width: parent.width
                spacing: 16

                // ===== TAB 0 — CONTROLLI =====
                Column {
                    width: parent.width
                    spacing: 16
                    visible: Ui.dashTab === 0

                    Grid {
                        id: appsGrid
                        width: parent.width
                        columns: 3
                        spacing: 8
                        Repeater {
                            model: Sys.quickApps.length
                            delegate: Rectangle {
                                property var app: Sys.quickApps[index]
                                width: (appsGrid.width - 16) / 3
                                height: 52
                                radius: 10
                                color: hov.containsMouse ? Ui.glass(Theme.surface_bright, 0.7) : Theme.surface
                                border.color: Ui.glass(Theme.on_surface, 0.08)
                                border.width: 1
                                Behavior on color { ColorAnimation { duration: Ui.durFast } }
                                MouseArea {
                                    id: hov
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Ui.exec(app[2])
                                }
                                Row {
                                    anchors.centerIn: parent
                                    spacing: 8
                                    Text {
                                        text: app[0]
                                        font.family: Ui.mono
                                        font.pixelSize: 16
                                        color: Theme.on_surface_variant
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Text {
                                        text: app[1]
                                        font.family: Ui.sans
                                        font.pixelSize: 11
                                        color: Theme.on_surface
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                            }
                        }
                    }

                    Column {
                        width: parent.width
                        spacing: 8
                        Section { text: I18n.t("dash.switches") }
                        Grid {
                            width: parent.width
                            columns: 2
                            spacing: 8
                            ToggleTile { icon: "󰤨"; label: "Wi-Fi"; checked: Networking.wifiEnabled; status: Networking.wifiEnabled ? I18n.t("dash.status.on") : I18n.t("dash.status.off"); onToggled: (next) => Networking.wifiEnabled = next }
                            ToggleTile { icon: "󰂯"; label: "Bluetooth"; checked: win.btEnabled(); status: win.btEnabled() ? I18n.t("dash.status.on") : I18n.t("dash.status.off"); onToggled: (next) => win.setBt(next) }
                            ToggleTile { icon: "󰛲"; label: I18n.t("dash.dnd"); checked: Sys.dnd; status: Sys.dnd ? I18n.t("dash.dnd.silent") : I18n.t("dash.dnd.active"); accent: Theme.warning; onToggled: (next) => Ui.exec("dunstctl set-paused " + (next ? "true" : "false")) }
                            ToggleTile { icon: "󰅶"; label: I18n.t("dash.caffeine"); checked: Sys.caffeine; status: Sys.caffeine ? I18n.t("dash.caffeine.blocked") : I18n.t("dash.caffeine.off"); accent: Theme.warning; onToggled: () => Ui.exec(Sys.scriptDir + "/caffeine.sh toggle") }
                        }
                    }

                    Column {
                        width: parent.width
                        spacing: 8
                        Section { text: I18n.t("dash.battery") }
                        Card {
                            visible: UPower.displayDevice && UPower.displayDevice.isPresent
                            Row {
                                width: parent.width
                                height: 36
                                spacing: 12
                                Text {
                                    text: win.batIcon()
                                    font.family: Ui.mono
                                    font.pixelSize: 16
                                    color: win.batLow() ? Theme.accent : Theme.on_surface_variant
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 0
                                    Text {
                                        text: win.batPct() + "%"
                                        font.family: Ui.mono
                                        font.pixelSize: 24
                                        font.weight: 500
                                        color: Theme.on_surface
                                    }
                                    Text {
                                        text: win.batStatus()
                                        font.family: Ui.sans
                                        font.pixelSize: 11
                                        color: win.batLow() ? Theme.accent : Theme.on_surface_variant
                                    }
                                }
                                Item { width: 1; height: 1 }
                                Text {
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: win.batTime()
                                    font.family: Ui.sans
                                    font.pixelSize: 11
                                    color: Theme.on_surface_variant
                                }
                            }
                            Divider {}
                            Row {
                                width: parent.width
                                spacing: 8
                                Stat { label: I18n.t("dash.battery.health"); value: win.batHealth() }
                                Stat { label: I18n.t("dash.battery.power"); value: win.batPower() }
                                Stat { label: I18n.t("dash.battery.capacity"); value: win.batCapacity() }
                            }
                        }
                    }

                    Column {
                        width: parent.width
                        spacing: 8
                        Section { text: I18n.t("dash.keyboard") }
                        Card {
                            Item {
                                width: parent.width
                                height: 28
                                Row {
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 12
                                    Text {
                                        text: "󰌌"
                                        font.family: Ui.mono
                                        font.pixelSize: 16
                                        color: Theme.on_surface_variant
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Column {
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 2
                                        Text {
                                            text: Sys.kbLayout
                                            font.family: Ui.mono
                                            font.pixelSize: 13
                                            color: Theme.on_surface
                                        }
                                        Text {
                                            text: I18n.t("dash.keyboard.change")
                                            font.family: Ui.sans
                                            font.pixelSize: 11
                                            color: Theme.on_surface_variant
                                        }
                                    }
                                }
                                Text {
                                    text: "󰅂"
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    font.family: Ui.mono
                                    font.pixelSize: 14
                                    color: Theme.on_surface_variant
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Ui.exec(Sys.scriptDir + "/kb_layout.sh cycle")
                                }
                            }
                        }
                    }

                    Column {
                        width: parent.width
                        spacing: 8
                        Section { text: I18n.t("dash.audio") }
                        Card {
                            Row {
                                width: parent.width
                                height: 20
                                spacing: 12
                                Text {
                                    text: "󰃠"
                                    font.family: Ui.mono
                                    font.pixelSize: 16
                                    color: Theme.on_surface_variant
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Slide {
                                    width: parent.width - 16 - 12 - 36 - 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    from: 0
                                    to: 100
                                    value: Sys.brightness
                                    accent: Theme.accent
                                    onMoved: (v) => Ui.exec("brightnessctl -q set " + Math.round(v) + "%")
                                }
                                Text {
                                    text: (Sys.brightness || 0) + "%"
                                    width: 36
                                    horizontalAlignment: Text.AlignRight
                                    font.family: Ui.mono
                                    font.pixelSize: 11
                                    color: Theme.on_surface_variant
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                            Row {
                                width: parent.width
                                height: 20
                                spacing: 12
                                Text {
                                    text: "󰕾"
                                    font.family: Ui.mono
                                    font.pixelSize: 16
                                    color: Theme.on_surface_variant
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Slide {
                                    width: parent.width - 16 - 12 - 36 - 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    from: 0
                                    to: 100
                                    value: Sys.volume
                                    accent: Theme.accent
                                    onMoved: (v) => Ui.exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + Math.round(v) + "%")
                                }
                                Text {
                                    text: (Sys.volume || 0) + "%"
                                    width: 36
                                    horizontalAlignment: Text.AlignRight
                                    font.family: Ui.mono
                                    font.pixelSize: 11
                                    color: Theme.on_surface_variant
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                        }
                    }

                    Column {
                        width: parent.width
                        spacing: 8
                        Section { text: I18n.t("dash.power") }
                        Row {
                            width: parent.width
                            spacing: 8
                            PowerBtn { icon: "󰌾"; label: I18n.t("dash.power.lock"); onClicked: () => Ui.exec("loginctl lock-session") }
                            PowerBtn { icon: "󰤄"; label: I18n.t("dash.power.suspend"); onClicked: () => Ui.exec("systemctl suspend") }
                            PowerBtn { icon: "󰜉"; label: I18n.t("dash.power.reboot"); onClicked: () => Ui.exec("systemctl reboot") }
                            PowerBtn { icon: "󰐥"; label: I18n.t("dash.power.shutdown"); danger: true; onClicked: () => Ui.exec("systemctl poweroff") }
                        }
                    }
                }

                // ===== TAB 1 — MEDIA =====
                Column {
                    width: parent.width
                    spacing: 16
                    visible: Ui.dashTab === 1

                    Card {
                        visible: win.player() !== null
                        Row {
                            width: parent.width
                            spacing: 12
                            Rectangle {
                                width: 56
                                height: 56
                                radius: 8
                                clip: true
                                color: Theme.surface_bright
                                Image {
                                    anchors.fill: parent
                                    source: win.player() ? win.player().trackArtUrl : ""
                                    asynchronous: true
                                    fillMode: Image.PreserveAspectCrop
                                }
                            }
                            Column {
                                width: parent.width - 68
                                spacing: 2
                                Text {
                                    text: win.player() ? win.player().identity : ""
                                    font.family: Ui.sans
                                    font.pixelSize: 11
                                    color: Theme.on_surface_variant
                                    elide: Text.ElideRight
                                    width: parent.width
                                }
                                Text {
                                    text: win.player() ? (win.player().trackTitle || I18n.t("dash.media.unknownTitle")) : ""
                                    font.family: Ui.sans
                                    font.pixelSize: 13
                                    font.weight: 500
                                    color: Theme.on_surface
                                    elide: Text.ElideRight
                                    width: parent.width
                                }
                                Text {
                                    text: win.player() ? (win.player().trackArtist || I18n.t("dash.media.unknownArtist")) : ""
                                    font.family: Ui.sans
                                    font.pixelSize: 11
                                    color: Theme.on_surface_variant
                                    elide: Text.ElideRight
                                    width: parent.width
                                }
                            }
                        }

                        Row {
                            width: parent.width
                            height: 20
                            spacing: 12
                            Text {
                                text: win.fmtTime(win.player() ? win.player().position : 0)
                                width: 34
                                font.family: Ui.mono
                                font.pixelSize: 11
                                color: Theme.on_surface_variant
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Slide {
                                width: parent.width - 34 - 34 - 24
                                anchors.verticalCenter: parent.verticalCenter
                                from: 0
                                to: win.player() ? Math.max(1, win.player().length) : 1
                                value: win.player() ? win.player().position : 0
                                accent: Theme.accent
                                onMoved: (v) => { if (win.player() && win.player().canSeek) win.player().position = v; }
                            }
                            Text {
                                text: win.fmtTime(win.player() ? win.player().length : 0)
                                width: 34
                                horizontalAlignment: Text.AlignRight
                                font.family: Ui.mono
                                font.pixelSize: 11
                                color: Theme.on_surface_variant
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        Row {
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: 8
                            MediaBtn { icon: "󰒮"; onClicked: () => { if (win.player() && win.player().canGoPrevious) win.player().previous(); } }
                            MediaBtn {
                                icon: win.player() && win.player().isPlaying ? "󰏤" : "󰐊"
                                onClicked: () => { if (win.player()) win.player().togglePlaying(); }
                            }
                            MediaBtn { icon: "󰒭"; onClicked: () => { if (win.player() && win.player().canGoNext) win.player().next(); } }
                        }
                    }

                    Card {
                        visible: win.player() === null
                        Column {
                            width: parent.width
                            spacing: 8
                            Item { width: 1; height: 8 }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "󰝚"
                                font.family: Ui.mono
                                font.pixelSize: 20
                                color: Theme.on_surface_variant
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: I18n.t("dash.media.empty")
                                font.family: Ui.sans
                                font.pixelSize: 12
                                color: Theme.on_surface_variant
                            }
                        }
                    }

                    Column {
                        width: parent.width
                        spacing: 8
                        visible: win.cavaActive()
                        Section { text: I18n.t("dash.media.live") }
                        Card {
                            Row {
                                width: parent.width
                                height: 48
                                spacing: 2
                                Repeater {
                                    model: Sys.cava ? Math.min(Sys.cava.length, Math.floor((parent.width + 2) / 6)) : 0
                                    delegate: Rectangle {
                                        width: 4
                                        height: Math.max(2, (Sys.cava[index] || 0) * 0.45)
                                        radius: 1
                                        color: Theme.accent
                                        opacity: 0.85
                                        anchors.bottom: parent.bottom
                                    }
                                }
                            }
                        }
                    }
                }

                // ===== TAB 2 — SISTEMA =====
                Column {
                    width: parent.width
                    spacing: 16
                    visible: Ui.dashTab === 2

                    Column {
                        width: parent.width
                        spacing: 8
                        Section { text: I18n.t("dash.machine") }
                        Card {
                            Row {
                                width: parent.width
                                height: 28
                                spacing: 12
                                Text {
                                    text: Sys.weatherIcon
                                    font.family: Ui.mono
                                    font.pixelSize: 16
                                    color: Theme.on_surface_variant
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Text {
                                    text: win.fmtTemp(Sys.weatherTemp)
                                    font.family: Ui.mono
                                    font.pixelSize: 14
                                    color: Theme.on_surface
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Text {
                                    text: Sys.weatherDesc
                                    anchors.verticalCenter: parent.verticalCenter
                                    font.family: Ui.sans
                                    font.pixelSize: 11
                                    color: Theme.on_surface_variant
                                    elide: Text.ElideRight
                                    width: parent.width - 72
                                }
                            }
                            Divider {}
                            Column {
                                width: parent.width
                                spacing: 4
                                InfoRow { label: I18n.t("dash.machine.kernel"); value: Sys.kernel }
                                InfoRow { label: I18n.t("dash.machine.cpu"); value: Sys.cpuModel }
                                InfoRow { label: I18n.t("dash.machine.ram"); value: Sys.memInfo }
                                InfoRow { label: I18n.t("dash.machine.network"); value: "↓" + win.fmtRate(Sys.netDown) + "  ↑" + win.fmtRate(Sys.netUp) }
                            }
                        }
                    }

                    Column {
                        width: parent.width
                        spacing: 8
                        Section { text: I18n.t("dash.performance") }
                        Card {
                            Column {
                                width: parent.width
                                spacing: 6
                                PerfRow {
                                    label: I18n.t("dash.perf.cpu")
                                    pct: Sys.cpu
                                    meta: win.tempLabel(Sys.cpuTemp)
                                    hot: win.cpuHot()
                                    fill: Theme.accent
                                }
                                PerfRow {
                                    label: I18n.t("dash.perf.ram")
                                    pct: Sys.mem
                                    meta: ""
                                    fill: Ui.glass(Theme.on_surface, 0.40)
                                }
                                PerfRow {
                                    label: I18n.t("dash.perf.igpu")
                                    pct: Sys.gpu
                                    meta: win.tempLabel(Sys.gpuTemp)
                                    fill: Ui.glass(Theme.on_surface, 0.40)
                                }
                                PerfRow {
                                    label: I18n.t("dash.perf.nvidia")
                                    pct: Sys.nvidiaOff ? "0" : Sys.nvidiaUtil
                                    meta: Sys.nvidiaOff ? "off" : win.tempLabel(Sys.nvidiaTemp)
                                    hot: !Sys.nvidiaOff && (parseInt(Sys.nvidiaTemp) || 0) >= 80
                                    fill: Ui.glass(Theme.on_surface, 0.40)
                                }
                            }
                        }
                    }

                    Column {
                        width: parent.width
                        spacing: 8
                        Section { text: I18n.t("dash.hardware") }
                        Grid {
                            width: parent.width
                            columns: 3
                            spacing: 8
                            ToolBtn { icon: "󰓅"; label: Sys.cpuProfile; onClicked: () => Ui.exec(Sys.scriptDir + "/cpu_profile_cycle.sh") }
                            ToolBtn { icon: "󱐋"; label: Sys.shiftMode; visible: win.hasMsiEc(); onClicked: () => Ui.exec(Sys.scriptDir + "/shift_mode_cycle.sh") }
                            ToolBtn { icon: "󰈐"; label: Sys.fanMode; visible: win.hasMsiEc(); onClicked: () => Ui.exec(Sys.scriptDir + "/fan_mode_cycle.sh") }
                            ToolBtn { icon: "󰜍"; label: Sys.turbo; onClicked: () => Ui.exec(Sys.scriptDir + "/turbo_toggle.sh") }
                            ToolBtn { icon: "󰌌"; label: Sys.kbdProfile; onClicked: () => Ui.exec(Sys.scriptDir + "/kbd_cycle.sh") }
                        }
                    }
                }

                // ===== TAB 3 — NOTIFICHE =====
                Column {
                    width: parent.width
                    spacing: 8
                    visible: Ui.dashTab === 3

                    Item {
                        width: parent.width
                        height: 20
                        Text {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            text: win.notifLabel()
                            font.family: Ui.sans
                            font.pixelSize: 12
                            color: Theme.on_surface_variant
                        }
                        Text {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: I18n.t("dash.notif.clear")
                            font.family: Ui.sans
                            font.pixelSize: 12
                            color: clearMouse.containsMouse ? Theme.on_surface : Theme.accent
                            visible: Sys.notifCount > 0
                            Behavior on color { ColorAnimation { duration: Ui.durFast } }
                            MouseArea {
                                id: clearMouse
                                anchors.fill: parent
                                anchors.margins: -4
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Ui.exec("dunstctl history-clear")
                            }
                        }
                    }

                    Column {
                        width: parent.width
                        spacing: 8
                        visible: Sys.notifCount === 0
                        Item { width: 1; height: 12 }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "󰂚"
                            font.family: Ui.mono
                            font.pixelSize: 20
                            color: Theme.on_surface_variant
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: I18n.t("dash.notif.none")
                            font.family: Ui.sans
                            font.pixelSize: 12
                            color: Theme.on_surface_variant
                        }
                    }

                    Repeater {
                        model: Sys.notifications
                        delegate: Rectangle {
                            width: parent.width
                            height: notifCol.implicitHeight + 24
                            radius: 10
                            color: Theme.surface
                            border.color: Ui.glass(Theme.on_surface, 0.08)
                            border.width: 1
                            Column {
                                id: notifCol
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 2
                                Text {
                                    text: modelData.appname
                                    font.family: Ui.sans
                                    font.pixelSize: 11
                                    color: Theme.on_surface_variant
                                    elide: Text.ElideRight
                                    width: parent.width
                                }
                                Text {
                                    text: modelData.summary
                                    font.family: Ui.sans
                                    font.pixelSize: 12
                                    color: Theme.on_surface
                                    elide: Text.ElideRight
                                    width: parent.width
                                }
                                Text {
                                    text: modelData.body
                                    font.family: Ui.sans
                                    font.pixelSize: 11
                                    color: Theme.on_surface_variant
                                    elide: Text.ElideRight
                                    width: parent.width
                                    visible: modelData.body !== ""
                                }
                            }
                        }
                    }
                }
            }

            // indicatore di scorrimento, discreto
            Rectangle {
                property real maxScroll: Math.max(1, flick.contentHeight - flick.height)
                visible: flick.contentHeight > flick.height + 1
                width: 2
                radius: 1
                height: Math.max(24, flick.height * flick.height / Math.max(1, flick.contentHeight))
                x: flick.width - 4
                y: flick.contentY + flick.contentY * (flick.height - height) / maxScroll
                color: Ui.glass(Theme.on_surface, 0.20)
            }
        }
    }
}
