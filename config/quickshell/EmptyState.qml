// ============================================================
//  NEO — EmptyState.qml · segnaposto quando una scheda non ha contenuto.
// ============================================================
import QtQuick

Item {
    id: root
    property string icon: ""
    property string text: ""
    width: parent ? parent.width : 0
    height: 168

    Column {
        anchors.centerIn: parent
        spacing: 12
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 56
            height: 56
            radius: 28
            color: Ui.fill
            Glyph { anchors.centerIn: parent; text: root.icon; font.pixelSize: 24 }
        }
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: root.text; dim: true }
    }
}
