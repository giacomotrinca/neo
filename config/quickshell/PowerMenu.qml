// ============================================================
//  NEO — PowerMenu.qml · menu di spegnimento.
// ============================================================
import QtQuick
import Quickshell

PanelWindow {
    id: win
    visible: Ui.powerOpen
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    anchors.top: true
    anchors.right: true
    margins.top: 52
    margins.right: 12

    implicitWidth: 260
    implicitHeight: surface.implicitHeight

    component Action: Rectangle {
        id: root
        property string icon: ""
        property string label: ""
        property bool danger: false
        signal clicked()
        width: parent.width
        height: 40
        radius: 8
        color: hover.containsMouse ? Ui.glass(Theme.surface_bright, 0.7) : "transparent"
        Behavior on color { ColorAnimation { duration: Ui.durFast } }

        MouseArea {
            id: hover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12
            Text {
                text: root.icon
                font.family: Ui.mono
                font.pixelSize: 16
                color: hover.containsMouse && root.danger ? Theme.accent : Theme.on_surface_variant
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: root.label
                font.family: Ui.sans
                font.pixelSize: 13
                color: hover.containsMouse && root.danger ? Theme.accent : Theme.on_surface
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    Surface {
        id: surface
        width: win.implicitWidth
        height: win.implicitHeight
        y: win.visible ? 0 : -6
        opacity: win.visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Ui.durPanel; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: Ui.durPanel; easing.type: Easing.OutCubic } }

        Text {
            text: I18n.t("power.title")
            font.family: Ui.sans
            font.pixelSize: 12
            font.weight: 500
            color: Theme.on_surface_variant
        }

        Column {
            width: parent.width
            spacing: 2
            Action {
                icon: "󰌾"
                label: I18n.t("power.lock")
                onClicked: { Ui.powerOpen = false; Ui.exec("loginctl lock-session"); }
            }
            Action {
                icon: "󰐥"
                label: I18n.t("power.shutdown")
                danger: true
                onClicked: { Ui.powerOpen = false; Ui.exec("systemctl poweroff"); }
            }
            Action {
                icon: "󰜉"
                label: I18n.t("power.reboot")
                onClicked: { Ui.powerOpen = false; Ui.exec("systemctl reboot"); }
            }
            Action {
                icon: "󰍃"
                label: I18n.t("power.logout")
                danger: true
                onClicked: { Ui.powerOpen = false; Ui.logout(); }
            }
        }
    }
}
