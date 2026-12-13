// ============================================================
//  NEO — Bar.qml · barra superiore a tre capsule.
//  Sinistra workspace · centro orologio · destra stato.
// ============================================================
import QtQuick
import Quickshell
import Quickshell.Hyprland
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
        function btIcon() {
            var a = Bluetooth.defaultAdapter;
            if (!a || !a.enabled) return "󰂲";
            return Bluetooth.devices.values.some(d => d.connected) ? "󰂱" : "󰂯";
        }

        function btTip() {
            var names = Bluetooth.devices.values.filter(d => d.connected).map(d => d.name);
            return names.length > 0 ? names.join(" · ") : I18n.t("bar.bluetooth");
        }

        // ===== SINISTRA: workspace =====
        // L'attivo si allunga in una capsula rossa; gli altri restano tondi,
        // più chiari se contengono finestre.
        Pill {
            x: 12
            y: 6
            padX: 5
            spacing: 4

            WheelSteps { id: wsWheel; cooldown: 120; onStep: (dir) => Hyprland.dispatch('hl.dsp.focus({ workspace = "e' + (dir > 0 ? "-1" : "+1") + '" })') }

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
                        onWheel: (w) => wsWheel.feed(w.angleDelta.y)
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
                    id: tray
                    required property var modelData
                    width: 28
                    height: 28
                    anchors.verticalCenter: parent.verticalCenter

                    function openMenu() {
                        Ui.closeAll();
                        Ui.hideTip();
                        var p = tray.mapToItem(null, 0, tray.height + 8);
                        tray.modelData.display(bar, p.x, p.y);
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: 14
                        color: trayMouse.containsMouse ? Ui.fillHover : "transparent"
                        Behavior on color { ColorAnimation { duration: Ui.durFast } }
                    }
                    Image {
                        source: tray.modelData.icon
                        sourceSize: Qt.size(32, 32)
                        width: 16
                        height: 16
                        anchors.centerIn: parent
                    }
                    MouseArea {
                        id: trayMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        onEntered: Ui.showTip(tray, tray.modelData.tooltipTitle || tray.modelData.title || "")
                        onExited: Ui.hideTip()
                        onClicked: (m) => {
                            if (m.button === Qt.MiddleButton) tray.modelData.secondaryActivate();
                            else if (tray.modelData.hasMenu && (m.button === Qt.RightButton || tray.modelData.onlyMenu)) tray.openMenu();
                            else tray.modelData.activate();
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
                wheelCooldown: 500
                onScrolled: (dir) => { if (dir > 0) Media.next(); else Media.previous(); }
            }
            ModBtn {
                icon: Wifi.icon
                label: Wifi.ssid
                maxLabelWidth: 110
                active: Ui.wifiOpen
                tip: Wifi.net ? Wifi.ssid + " · " + Wifi.signal + "%" : I18n.t("bar.wifi")
                onClicked: Ui.toggleWifi(this)
            }
            ModBtn {
                icon: bar.btIcon()
                active: Ui.btOpen
                tip: bar.btTip()
                onClicked: Ui.toggleBt(this)
            }
            ModBtn {
                icon: Audio.icon
                label: Audio.volume + "%"
                alert: Audio.muted
                tip: Audio.muted ? I18n.t("bar.muted") : Audio.label(Audio.sink)
                onClicked: Audio.toggleMute()
                onRightClicked: Ui.exec("pavucontrol")
                onScrolled: (dir) => Audio.setVolume(Audio.volume + dir * 5)
            }
            // solo da acceso: tiene sveglio il PC e consuma batteria
            ModBtn {
                visible: Sys.caffeine
                icon: "󰅶"
                alert: true
                tip: I18n.t("bar.caffeine")
                onClicked: Sys.toggleCaffeine()
            }
            ModBtn {
                visible: Battery.present
                icon: Battery.icon
                label: Battery.pct + "%"
                alert: Battery.low
                alertColor: Theme.danger
                tip: Battery.time !== "" ? Battery.status + " · " + Battery.time : Battery.status
                onClicked: Ui.dashOpen && Ui.dashTab === 0 ? Ui.closeAll() : Ui.openDashTab(0)
            }
            ModBtn {
                icon: Sys.dnd ? "󰂛" : "󰂚"
                label: Sys.unread > 0 ? String(Sys.unread) : ""
                dot: Sys.unread > 0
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
