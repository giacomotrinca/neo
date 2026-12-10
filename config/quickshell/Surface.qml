// ============================================================
//  NEO — Surface.qml · contenitore dei pannelli: grafite piatto,
//  un solo hairline, nessuna tacca e nessun gradiente.
// ============================================================
import QtQuick
import Quickshell

Rectangle {
    id: root
    property int pad: Ui.padPanel
    readonly property int contentWidth: width - pad * 2

    radius: Ui.rPanel
    color: Theme.surface_container
    border.width: 1
    border.color: Ui.glass(Theme.on_surface, 0.08)

    implicitWidth: 344
    implicitHeight: col.implicitHeight + pad * 2

    default property alias content: col.data

    Column {
        id: col
        x: root.pad
        y: root.pad
        width: root.contentWidth
        spacing: 16
    }
}
