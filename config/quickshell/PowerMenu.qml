// ============================================================
//  NEO — PowerMenu.qml · menu di spegnimento.
// ============================================================
import QtQuick

Panel {
    id: win
    name: "power"
    panelWidth: 248

    component Action: Rectangle {
        id: root
        property string icon: ""
        property string label: ""
        property bool danger: false
        signal clicked()
        width: parent.width
        height: 44
        radius: Ui.rControl + 4
        color: hover.containsMouse ? (danger ? Ui.glass(Theme.danger, 0.16) : Ui.fillHover) : "transparent"
        Behavior on color { ColorAnimation { duration: Ui.durFast } }

        Glyph {
            id: glyph
            x: 12
            width: 20
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            font.pixelSize: 18
            color: root.danger ? Theme.danger : Theme.on_surface
        }
        Label {
            anchors.left: glyph.right
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            font.weight: 500
            color: root.danger ? Theme.danger : Theme.on_surface
        }
        MouseArea {
            id: hover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: { Ui.closeAll(); root.clicked(); }
        }
    }

    Column {
        // le righe hanno già il loro margine interno
        x: -6
        width: parent.width + 12
        spacing: 2
        Action { icon: "󰌾"; label: I18n.t("power.lock"); onClicked: Ui.exec("loginctl lock-session") }
        Action { icon: "󰤄"; label: I18n.t("power.suspend"); onClicked: Ui.exec("systemctl suspend") }
        Action { icon: "󰍃"; label: I18n.t("power.logout"); onClicked: Ui.logout() }
        Action { icon: "󰜉"; label: I18n.t("power.reboot"); onClicked: Ui.exec("systemctl reboot") }
        Action { icon: "󰐥"; label: I18n.t("power.shutdown"); danger: true; onClicked: Ui.exec("systemctl poweroff") }
    }
}
