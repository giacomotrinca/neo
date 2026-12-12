// ============================================================
//  NEO — Pill.qml · capsula della barra.
// ============================================================
import QtQuick

Rectangle {
    id: root
    property int padX: 4
    property int spacing: 2
    default property alias content: row.data

    radius: height / 2
    color: Ui.glass(Theme.surface, 0.84)
    border.color: Ui.hairline
    border.width: 1
    implicitWidth: row.implicitWidth + padX * 2
    implicitHeight: 36

    Row {
        id: row
        x: root.padX
        height: parent.height
        spacing: root.spacing
    }
}
