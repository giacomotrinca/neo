// ============================================================
//  NEO — Pill.qml · pillola piatta della barra.
//  Nessun gradiente, nessun riflesso: superficie + hairline.
// ============================================================
import QtQuick
import Quickshell

Rectangle {
    id: root

    radius: 12
    property int padX: 6
    property int padY: 0
    property int spacing: 2
    property int contentHeight: 32

    color: Ui.glass(Theme.surface, 0.82)
    border.color: Ui.glass(Theme.on_surface, 0.08)
    border.width: 1

    implicitWidth: row.implicitWidth + padX * 2
    implicitHeight: contentHeight + padY * 2

    default property alias content: row.data

    Row {
        id: row
        x: root.padX
        anchors.verticalCenter: parent.verticalCenter
        height: root.contentHeight
        spacing: root.spacing
    }
}
