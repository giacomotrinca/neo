// ============================================================
//  NEO — BluetoothPanel.qml · pannello Bluetooth.
// ============================================================
import QtQuick
import Quickshell
import Quickshell.Bluetooth

PanelWindow {
    id: win
    visible: Ui.btOpen
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    anchors.top: true
    anchors.right: true
    margins.top: 52
    margins.right: 12

    implicitWidth: 344
    implicitHeight: surface.implicitHeight

    property var adapter: Bluetooth.defaultAdapter

    function clickDevice(dev) {
        if (dev.connected) dev.disconnect();
        else if (dev.paired) dev.connect();
        else { dev.pair(); dev.connect(); }
    }
    function forgetDevice(dev) {
        if (dev.connected) dev.disconnect();
        dev.forget();
    }
    // devices può essere un ObjectModel: in quel caso serve .values.
    function deviceList() {
        if (!win.adapter) return [];
        var d = win.adapter.devices;
        if (d && d.values !== undefined) return d.values;
        return d || [];
    }

    Surface {
        id: surface
        width: win.implicitWidth
        height: win.implicitHeight
        y: win.visible ? 0 : -6
        opacity: win.visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Ui.durPanel; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: Ui.durPanel; easing.type: Easing.OutCubic } }

        PanelHeader {
            title: I18n.t("bt.title")
            action: win.adapter && win.adapter.discovering ? I18n.t("bt.scanning") : I18n.t("common.search")
            switchVisible: true
            switchChecked: win.adapter ? win.adapter.enabled : false
            onActionClicked: if (win.adapter) win.adapter.discovering = !win.adapter.discovering
            onSwitched: (next) => { if (win.adapter) win.adapter.enabled = next; }
        }

        Text {
            width: parent.width
            visible: !win.adapter || !win.adapter.enabled
            text: I18n.t("bt.off")
            font.family: Ui.sans
            font.pixelSize: 12
            color: Theme.on_surface_variant
        }

        Text {
            width: parent.width
            visible: win.adapter && win.adapter.enabled && win.deviceList().length === 0
            text: I18n.t("bt.none")
            font.family: Ui.sans
            font.pixelSize: 12
            color: Theme.on_surface_variant
        }

        Flickable {
            width: parent.width
            height: Math.min(devCol.implicitHeight, 356)
            visible: win.adapter && win.adapter.enabled && win.deviceList().length > 0
            contentWidth: width
            contentHeight: devCol.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: devCol
                width: parent.width
                spacing: 2

                Repeater {
                    model: (win.adapter && win.adapter.enabled) ? win.deviceList() : []
                    delegate: Rectangle {
                        id: row
                        width: devCol.width
                        height: 40
                        radius: 8
                        property var dev: modelData
                        color: hover.containsMouse ? Ui.glass(Theme.on_surface, 0.05) : "transparent"
                        Behavior on color { ColorAnimation { duration: Ui.durFast } }

                        Tick {
                            visible: dev.connected
                            vertical: true
                            anchors.left: parent.left
                            anchors.leftMargin: 2
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        MouseArea {
                            id: hover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: (mouse) => {
                                if (mouse.button === Qt.RightButton) win.forgetDevice(dev);
                                else win.clickDevice(dev);
                            }
                        }

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 8
                            spacing: 10

                            Text {
                                width: 16
                                text: "󰂯"
                                font.family: Ui.mono
                                font.pixelSize: 16
                                color: dev.connected ? Theme.on_surface : Theme.on_surface_variant
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                width: parent.width - 126
                                text: dev.name !== "" ? dev.name : dev.address
                                font.family: Ui.sans
                                font.pixelSize: 13
                                elide: Text.ElideRight
                                color: Theme.on_surface
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                width: 60
                                text: dev.batteryAvailable ? Math.round(dev.battery) + "%"
                                      : (dev.paired ? I18n.t("bt.paired") : "")
                                font.family: dev.batteryAvailable ? Ui.mono : Ui.sans
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                horizontalAlignment: Text.AlignRight
                                color: Theme.on_surface_variant
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Rectangle {
                                width: 6
                                height: 6
                                radius: 3
                                anchors.verticalCenter: parent.verticalCenter
                                color: dev.connected ? Theme.success : "transparent"
                            }
                        }
                    }
                }
            }
        }

        Text {
            width: parent.width
            visible: win.adapter && win.adapter.enabled && win.deviceList().length > 0
            text: I18n.t("bt.hint")
            font.family: Ui.sans
            font.pixelSize: 11
            color: Theme.on_surface_variant
        }
    }
}
