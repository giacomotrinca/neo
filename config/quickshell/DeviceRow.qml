// ============================================================
//  NEO — DeviceRow.qml · riga di una rete Wi-Fi o di un dispositivo.
// ============================================================
import QtQuick

Rectangle {
    id: root
    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property string trailing: ""
    property bool trailingIcon: false
    property bool connected: false
    property bool busy: false
    signal clicked()
    signal rightClicked()

    width: parent ? parent.width : 0
    height: 52
    radius: Ui.rControl + 4
    color: mouse.containsMouse ? Ui.fillHover : (connected ? Ui.fill : "transparent")
    opacity: busy ? 0.6 : 1
    Behavior on color { ColorAnimation { duration: Ui.durFast } }

    Rectangle {
        id: badge
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 36
        height: 36
        radius: 18
        color: root.connected ? Theme.accent : Ui.fill
        Glyph {
            anchors.centerIn: parent
            text: root.icon
            color: root.connected ? Theme.on_accent : Theme.on_surface
        }
    }
    Column {
        anchors.left: badge.right
        anchors.leftMargin: 12
        anchors.right: tail.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1
        Label { width: parent.width; text: root.title; font.weight: 500 }
        Label { width: parent.width; text: root.subtitle; visible: text !== ""; font.pixelSize: 11; dim: true }
    }
    Text {
        id: tail
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        text: root.trailing
        font.family: root.trailingIcon ? Ui.mono : Ui.sans
        font.features: Ui.tabular
        font.pixelSize: 12
        color: Theme.on_surface_variant
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (m) => {
            if (m.button === Qt.RightButton) root.rightClicked();
            else root.clicked();
        }
    }
}
