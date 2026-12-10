// ============================================================
//  NEO — PanelHeader.qml · titolo, azione testuale e switch.
// ============================================================
import QtQuick
import Quickshell

Item {
    id: root
    property string title: ""
    property string action: ""
    property bool switchVisible: false
    property bool switchChecked: false
    signal actionClicked()
    signal switched(bool next)

    width: parent ? parent.width : 0
    height: 32

    Text {
        id: titleLabel
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        text: root.title
        font.family: Ui.sans
        font.pixelSize: 13
        font.weight: 500
        color: Theme.on_surface
    }

    Row {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.action
            visible: root.action !== ""
            font.family: Ui.sans
            font.pixelSize: 12
            color: actionMouse.containsMouse ? Theme.on_surface : Theme.on_surface_variant
            Behavior on color { ColorAnimation { duration: Ui.durFast } }
            MouseArea {
                id: actionMouse
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.actionClicked()
            }
        }

        Toggle {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.switchVisible
            checked: root.switchChecked
            onToggled: (next) => root.switched(next)
        }
    }
}
