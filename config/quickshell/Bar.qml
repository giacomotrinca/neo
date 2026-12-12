// ============================================================
//  NEO — Bar.qml · barra superiore a tre capsule.
//  Sinistra workspace · centro orologio · destra stato.
// ============================================================
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.SystemTray

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: bar
        required property var modelData
        screen: modelData
        anchors.top: true
        anchors.left: true
        anchors.right: true
        color: "transparent"
        exclusiveZone: 48
        implicitHeight: 48
        focusable: false

        Component.onCompleted: Ui.barWindows = Ui.barWindows.concat([bar])
        Component.onDestruction: Ui.barWindows = Ui.barWindows.filter(w => w !== bar)

        // ---- icone ----
        function volIcon() {
            if (Sys.muted) return "󰝟";
            if (Sys.volume >= 66) return "󰕾";
            if (Sys.volume >= 33) return "󰖀";
            if (Sys.volume > 0) return "󰕿";
            return "󰸈";
        }
        // NB: Networking.devices / device.networks sono ObjectModel, non array JS:
        // si usa .values (devices.length e devices[i] valgono undefined).
        readonly property var wifiNet: {
            var devs = Networking.devices.values;
            for (var i = 0; i < devs.length; i++) {
                if (devs[i].type !== DeviceType.Wifi) continue;
                var nets = devs[i].networks.values;
                for (var j = 0; j < nets.length; j++)
                    if (nets[j].connected) return nets[j];
            }
            return null;
        }
        function wifiIcon() {
            if (!Networking.wifiEnabled) return "󰤮";
            if (!wifiNet) return "󰤯";
            var s = wifiNet.signalStrength * 100;   // 0..1, non 0..100
            if (s >= 80) return "󰤨";
            if (s >= 60) return "󰤥";
            if (s >= 40) return "󰤢";
            if (s >= 20) return "󰤟";
            return "󰤯";
        }
        function wifiLabel() {
            if (Ui.preview) return "Home";
            return Networking.wifiEnabled && wifiNet ? wifiNet.name : "";
        }
        function btIcon() {
            var a = Bluetooth.defaultAdapter;
            if (!a || !a.enabled) return "󰂲";
            return Bluetooth.devices.values.some(d => d.connected) ? "󰂱" : "󰂯";
        }

        // ===== SINISTRA: workspace =====
        // L'attivo si allunga in una capsula rossa; gli altri restano tondi,
        // più chiari se contengono finestre.
        Pill {
            x: 12
            y: 6
            padX: 5
            spacing: 4

            Repeater {
                model: Hyprland.workspaces.values.filter(w => w.id > 0).sort((a, b) => a.id - b.id)
                delegate: Rectangle {
                    id: wsBtn
                    required property var modelData
                    readonly property var ws: modelData
                    readonly property bool busy: ws.toplevels.values.length > 0

                    anchors.verticalCenter: parent.verticalCenter
                    width: ws.active ? 42 : 26
                    height: 26
                    radius: 13
                    color: ws.active ? Theme.accent
                         : ws.urgent ? Ui.glass(Theme.warning, 0.30)
                         : wsMouse.containsMouse ? Ui.glass(Theme.on_surface, 0.16)
                         : (busy ? Ui.fill : "transparent")
                    Behavior on width { NumberAnimation { duration: Ui.durMove; easing.type: Easing.OutCubic } }
                    Behavior on color { ColorAnimation { duration: Ui.durFast } }

                    Label {
                        anchors.centerIn: parent
                        text: wsBtn.ws.id
                        font.pixelSize: 12
                        font.weight: 600
                        color: wsBtn.ws.active ? Theme.on_accent
                             : (wsBtn.busy ? Theme.on_surface : Theme.on_surface_variant)
                    }
                    MouseArea {
                        id: wsMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: Ui.showTip(wsBtn, I18n.t("bar.workspace", wsBtn.ws.id))
                        onExited: Ui.hideTip()
                        onClicked: wsBtn.ws.activate()
                    }
                }
            }
        }

        // ===== CENTRO: orologio =====
        Pill {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 6

            Rectangle {
                id: clockBtn
                anchors.verticalCenter: parent.verticalCenter
                width: clockRow.implicitWidth + 24
                height: 28
                radius: 14
                color: Ui.calOpen ? Ui.glass(Theme.on_surface, 0.16)
                     : (clockMouse.containsMouse ? Ui.fillHover : "transparent")
                Behavior on color { ColorAnimation { duration: Ui.durFast } }

                Row {
                    id: clockRow
                    anchors.centerIn: parent
                    spacing: 8
                    Label {
                        id: clockTime
                        text: Sys.time
                        font.pixelSize: 14
                        font.weight: 600
                    }
                    Label {
                        text: Sys.date
                        anchors.baseline: clockTime.baseline
                        font.pixelSize: 12
                        dim: true
                    }
                }
                MouseArea {
                    id: clockMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Ui.toggleCal()
                    onEntered: Ui.showTip(clockBtn, I18n.t("bar.calendar"))
                    onExited: Ui.hideTip()
                }
            }
        }

        // ===== DESTRA: tray · media · rete · audio · batteria · power =====
        Pill {
            anchors.right: parent.right
            anchors.rightMargin: 12
            y: 6

            Repeater {
                model: SystemTray.items
                delegate: Item {
                    width: 28
                    height: 28
                    anchors.verticalCenter: parent.verticalCenter
                    Image {
                        source: modelData.icon
                        sourceSize: Qt.size(32, 32)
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

            ModBtn {
                visible: Media.player !== null
                icon: Media.playing ? "󰏤" : "󰐊"
                label: Media.artist !== "" ? Media.title + " · " + Media.artist : Media.title
                maxLabelWidth: 170
                tip: I18n.t("bar.player")
                onClicked: Media.toggle()
                onRightClicked: Ui.openDashTab(1)
                onScrolled: (delta) => { if (delta > 0) Media.next(); else Media.previous(); }
            }
            ModBtn {
                icon: bar.wifiIcon()
                label: bar.wifiLabel()
                maxLabelWidth: 110
                active: Ui.wifiOpen
                tip: I18n.t("bar.wifi")
                onClicked: Ui.toggleWifi()
            }
            ModBtn {
                icon: bar.btIcon()
                active: Ui.btOpen
                tip: I18n.t("bar.bluetooth")
                onClicked: Ui.toggleBt()
            }
            ModBtn {
                icon: bar.volIcon()
                label: Sys.volume + "%"
                alert: Sys.muted
                tip: Sys.muted ? I18n.t("bar.muted") : I18n.t("bar.volume")
                onClicked: Sys.toggleMute()
                onRightClicked: Ui.exec("pavucontrol")
                onScrolled: (delta) => Sys.setVolume(Sys.volume + (delta > 0 ? 5 : -5))
            }
            ModBtn {
                visible: Battery.present
                icon: Battery.icon
                label: Battery.pct + "%"
                alert: Battery.low
                alertColor: Theme.danger
                tip: Battery.time !== "" ? Battery.status + " · " + Battery.time : Battery.status
                onClicked: Ui.exec("~/.config/hypr/scripts/power-manager.sh toggle")
            }
            ModBtn {
                icon: Sys.dnd ? "󰂛" : "󰂚"
                label: Sys.notifCount > 0 ? String(Sys.notifCount) : ""
                alert: Sys.dnd
                active: Ui.dashOpen && Ui.dashTab === 3
                tip: I18n.t("bar.notifications")
                onClicked: { if (active) Ui.closeAll(); else Ui.openDashTab(3); }
                onRightClicked: Sys.setDnd(!Sys.dnd)
            }
            ModBtn {
                icon: "󰒓"
                active: Ui.dashOpen && Ui.dashTab !== 3
                tip: I18n.t("bar.controls")
                onClicked: { if (active) Ui.closeAll(); else Ui.openDashTab(0); }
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
