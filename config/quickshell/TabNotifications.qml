// ============================================================
//  NEO — TabNotifications.qml · cronologia di dunst.
// ============================================================
import QtQuick

Column {
    id: root
    spacing: 10

    Item {
        visible: Sys.notifCount > 0
        width: parent.width
        height: 28
        Label {
            x: 4
            anchors.verticalCenter: parent.verticalCenter
            text: Sys.notifCount === 1 ? I18n.t("dash.notif.one") : I18n.t("dash.notif.many", Sys.notifCount)
            font.pixelSize: 12
            dim: true
        }
        Rectangle {
            anchors.right: parent.right
            width: clear.implicitWidth + 24
            height: 28
            radius: 14
            color: clearMouse.containsMouse ? Ui.fillHover : Ui.fill
            Behavior on color { ColorAnimation { duration: Ui.durFast } }
            Label { id: clear; anchors.centerIn: parent; text: I18n.t("dash.notif.clear"); font.pixelSize: 12; font.weight: 500 }
            MouseArea {
                id: clearMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Sys.clearNotifications()
            }
        }
    }

    ListView {
        width: parent.width
        height: Math.min(contentHeight, 480)
        visible: count > 0
        model: Sys.notifications
        spacing: 8
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        delegate: Card {
            required property var modelData
            width: ListView.view.width
            spacing: 3
            Label {
                width: parent.width
                text: modelData.appname
                font.pixelSize: 11
                color: String(modelData.urgency).toUpperCase() === "CRITICAL" ? Theme.danger : Theme.on_surface_variant
            }
            Label { width: parent.width; text: modelData.summary; font.weight: 600 }
            Label {
                width: parent.width
                visible: text !== ""
                text: modelData.body
                font.pixelSize: 12
                dim: true
                wrapMode: Text.Wrap
                maximumLineCount: 3
            }
        }
    }

    EmptyState {
        visible: Sys.notifCount === 0
        icon: "󰂚"
        text: I18n.t("dash.notif.none")
    }
}
