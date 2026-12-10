// ============================================================
//  NEO — Toggle.qml · interruttore 36×20 controllato esternamente.
// ============================================================
import QtQuick
import Quickshell

Item {
    id: root
    property bool checked: false
    property color accent: Theme.accent
    signal toggled(bool next)

    implicitWidth: 36
    implicitHeight: 20

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }

    Rectangle {
        id: track
        width: 36
        height: 20
        radius: 10
        anchors.centerIn: parent
        color: root.checked ? root.accent : Theme.surface_bright
        border.width: root.checked ? 0 : 1
        border.color: Ui.glass(Theme.on_surface, 0.10)
        Behavior on color { ColorAnimation { duration: Ui.durFast } }

        Rectangle {
            id: knob
            width: 14
            height: 14
            radius: 7
            color: root.checked ? Theme.on_accent : Theme.on_surface_variant
            y: 3
            x: root.checked ? 19 : 3
            Behavior on x { NumberAnimation { duration: Ui.durFast; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: Ui.durFast } }
        }
    }
}
