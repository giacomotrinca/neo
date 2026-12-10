// ============================================================
//  NEO — Bar.qml · barra superiore a tre pillole piatte.
//  Sinistra workspace · centro orologio · destra stato.
// ============================================================
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import Quickshell.Services.SystemTray
import Quickshell.Services.Mpris

Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData
        screen: modelData
        anchors.top: true
        anchors.left: true
        anchors.right: true
        color: "transparent"
        exclusiveZone: 48
        implicitHeight: 48
        focusable: false

        Component.onCompleted: Ui.barWindow = this

        // ---- icone ----
        function volIcon() {
            if (Sys.muted) return "󰝟";
            if (Sys.volume >= 66) return "󰕾";
            if (Sys.volume >= 33) return "󰖀";
            if (Sys.volume > 0) return "󰕿";
            return "󰸈";
        }
        function batIcon() {
            var pct = UPower.displayDevice ? UPower.displayDevice.percentage * 100 : 0;
            var st = UPower.displayDevice ? UPower.displayDevice.state : 0;
            if (st === UPowerDeviceState.Charging) return "󰂅";
            if (st === UPowerDeviceState.FullyCharged) return "󰁹";
            if (pct >= 75) return "󰂂";
            if (pct >= 50) return "󰁿";
            if (pct >= 25) return "󰁽";
            return "󰁻";
        }
        // NB: Networking.devices / device.networks sono ObjectModel, non array JS:
        // si usa .values (devices.length e devices[i] valgono undefined).
        function wifiNetworks() {
            var devs = Networking.devices.values;
            for (var i = 0; i < devs.length; i++) {
                if (devs[i].type === DeviceType.Wifi) return devs[i].networks.values;
            }
            return [];
        }
        function wifiIcon() {
            if (!Networking.wifiEnabled) return "󰤮";
            var nets = wifiNetworks();
            for (var i = 0; i < nets.length; i++) {
                var n = nets[i];
                if (n.connected) {
                    // signalStrength è 0..1, non 0..100.
                    var s = n.signalStrength * 100;
                    if (s >= 80) return "󰤨";
                    if (s >= 60) return "󰤥";
                    if (s >= 40) return "󰤢";
                    if (s >= 20) return "󰤟";
                    return "󰤯";
                }
            }
            return "󰤯";
        }
        function wifiLabel() {
            if (Ui.preview) return "Home";
            if (!Networking.wifiEnabled) return "";
            var nets = wifiNetworks();
            for (var i = 0; i < nets.length; i++) {
                if (nets[i].connected) return nets[i].name;
            }
            return "";
        }
        function batPct() {
            return UPower.displayDevice ? Math.round(UPower.displayDevice.percentage * 100) : 0;
        }
        function batCharging() {
            var st = UPower.displayDevice ? UPower.displayDevice.state : 0;
            return st === UPowerDeviceState.Charging || st === UPowerDeviceState.FullyCharged;
        }
        function batLow() {
            return batPct() <= 20 && !batCharging();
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
        function player() {
            if (!Mpris.players || Mpris.players.length === 0) return null;
            for (var i = 0; i < Mpris.players.length; i++) {
                if (Mpris.players[i] && Mpris.players[i].isPlaying) return Mpris.players[i];
            }
            return Mpris.players[0] || null;
        }
        function mediaIcon() {
            var p = player();
            if (!p) return "󰝚";
            return p.isPlaying ? "󰏤" : "󰐊";
        }
        function mediaLabel() {
            var p = player();
            if (!p) return "";
            var t = p.trackTitle || "—";
            var a = p.trackArtist || "";
            return a ? (t + " · " + a) : t;
        }
        function fmtRate(b) {
            if (b >= 1048576) return (b / 1048576).toFixed(1) + "M";
            if (b >= 1024) return Math.round(b / 1024) + "K";
            return b + "B";
        }

        // ===== SINISTRA: workspace =====
        Pill {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.top: parent.top
            anchors.topMargin: 8
            spacing: 2
            padX: 6

            Repeater {
                model: Hyprland.workspaces.values.filter(w => w.id > 0).sort((a, b) => a.id - b.id)
                delegate: Item {
                    property var ws: modelData
                    property bool hovered: false
                    width: 28
                    height: 32
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        anchors.fill: parent
                        radius: 8
                        color: ws.active ? Ui.glass(Theme.surface_bright, 0.85)
                             : (hovered ? Ui.glass(Theme.on_surface, 0.06) : "transparent")
                        Behavior on color { ColorAnimation { duration: Ui.durFast } }
                    }

                    Text {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -2
                        text: ws.id
                        font.family: Ui.sans
                        font.pixelSize: 12
                        font.weight: 500
                        color: ws.active ? Theme.on_surface
                             : (ws.toplevels.length > 0 ? Theme.on_surface : Ui.glass(Theme.on_surface_variant, 0.8))
                    }

                    // indicatore: tacca piena sull'attivo, linea corta sulle finestre aperte
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 3
                        width: ws.active ? 10 : (ws.toplevels.length > 0 ? 4 : 0)
                        height: 2
                        radius: 1
                        color: ws.active ? Theme.accent : Ui.glass(Theme.on_surface, 0.28)
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: { parent.hovered = true; Ui.tip = I18n.t("bar.workspace", ws.id); Ui.tipVisible = true; }
                        onExited: { parent.hovered = false; Ui.tipVisible = false; }
                        onClicked: ws.activate()
                    }
                }
            }
        }

        // ===== CENTRO: orologio =====
        Pill {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 8
            padX: 10

            Item {
                width: clockRow.implicitWidth
                height: 32
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Ui.toggleCal()
                    onEntered: { Ui.tip = I18n.t("bar.calendar"); Ui.tipVisible = true; }
                    onExited: Ui.tipVisible = false
                }
                Row {
                    id: clockRow
                    anchors.centerIn: parent
                    spacing: 8
                    Text {
                        text: Sys.time
                        font.family: Ui.mono
                        font.pixelSize: 13
                        font.weight: 500
                        color: Theme.on_surface
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: Sys.date
                        font.family: Ui.mono
                        font.pixelSize: 11
                        color: Theme.on_surface_variant
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        // ===== DESTRA: tray · media · rete · audio · batteria · power =====
        Pill {
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.top: parent.top
            anchors.topMargin: 8
            spacing: 2
            padX: 6

            Repeater {
                model: SystemTray.items
                delegate: Item {
                    width: 24
                    height: 32
                    anchors.verticalCenter: parent.verticalCenter
                    Image {
                        source: modelData.icon
                        width: 16
                        height: 16
                        anchors.centerIn: parent
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        onClicked: (mouse) => {
                            if (mouse.button === Qt.RightButton) modelData.secondaryActivate();
                            else modelData.activate();
                        }
                    }
                }
            }

            Item { width: 6; height: 1; anchors.verticalCenter: parent.verticalCenter }

            ModBtn {
                id: mediaBtn
                icon: mediaIcon()
                label: mediaLabel()
                maxLabelWidth: 140
                tip: I18n.t("bar.player")
                visible: player() !== null
                onClicked: { var p = player(); if (p) p.togglePlaying(); }
                onScrolled: (delta) => { var p = player(); if (!p) return; if (delta > 0) p.next(); else p.previous(); }
            }

            Item { width: 6; height: 1; anchors.verticalCenter: parent.verticalCenter }

            ModBtn {
                id: wifiBtn
                icon: wifiIcon()
                label: wifiLabel()
                maxLabelWidth: 110
                active: Ui.wifiOpen
                tip: I18n.t("bar.wifi")
                onClicked: Ui.toggleWifi()
            }

            ModBtn {
                id: btBtn
                icon: "󰂯"
                active: Ui.btOpen
                tip: I18n.t("bar.bluetooth")
                onClicked: Ui.toggleBt()
            }

            ModBtn {
                icon: Sys.dnd ? "󰂝" : "󰂚"
                label: Sys.notifCount > 0 ? String(Sys.notifCount) : ""
                mono: true
                accent: Theme.warning
                active: Sys.dnd
                tip: I18n.t("bar.notifications")
                onClicked: Ui.openDashTab(3)
                onRightClicked: Ui.exec("dunstctl set-paused " + (Sys.dnd ? "false" : "true"))
            }

            Item { width: 6; height: 1; anchors.verticalCenter: parent.verticalCenter }

            ModBtn {
                icon: volIcon()
                label: (Sys.volume || 0) + "%"
                mono: true
                accent: Theme.warning
                active: Sys.muted
                tip: Sys.muted ? I18n.t("bar.muted") : I18n.t("bar.volume")
                onClicked: Ui.exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
                onRightClicked: Ui.exec("pavucontrol")
                onScrolled: (delta) => Ui.exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + (delta > 0 ? "5%+" : "5%-"))
            }

            ModBtn {
                icon: batIcon()
                label: batPct() + "%"
                mono: true
                active: batLow()
                accent: Theme.accent
                visible: UPower.displayDevice && UPower.displayDevice.isPresent
                tip: batStatus() + " · " + batPct() + "%"
                onClicked: Ui.exec("~/.config/hypr/scripts/power-manager.sh toggle")
            }

            ModBtn {
                icon: "󰐥"
                active: Ui.powerOpen
                tip: I18n.t("bar.power")
                onClicked: Ui.togglePower()
            }
        }
    }
}
