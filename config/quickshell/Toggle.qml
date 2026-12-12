// ============================================================
//  NEO — Toggle.qml · interruttore controllato esternamente.
// ============================================================
import QtQuick

Rectangle {
    id: root
    property bool checked: false
    signal toggled(bool next)

    implicitWidth: 42
    implicitHeight: 24
    radius: height / 2
    color: checked ? Theme.accent : Ui.glass(Theme.on_surface, 0.16)
    Behavior on color { ColorAnimation { duration: Ui.durFast } }

    Rectangle {
        width: 18
        height: 18
        radius: 9
        y: 3
        x: root.checked ? root.width - width - 3 : 3
        color: Theme.on_surface
        Behavior on x { NumberAnimation { duration: Ui.durMove; easing.type: Easing.OutBack } }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
