// ============================================================
//  NEO — Surface.qml · fondo dei pannelli, traslucido sul blur di Hyprland.
// ============================================================
import QtQuick

Rectangle {
    id: root
    property int pad: Ui.padPanel
    default property alias content: col.data

    radius: Ui.rPanel
    color: Ui.glass(Theme.surface, 0.90)
    border.width: 1
    border.color: Ui.hairline
    implicitHeight: col.implicitHeight + pad * 2

    Column {
        id: col
        x: root.pad
        y: root.pad
        width: root.width - root.pad * 2
        spacing: 14
    }
}
