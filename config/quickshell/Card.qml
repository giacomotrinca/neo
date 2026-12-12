// ============================================================
//  NEO — Card.qml · gruppo di contenuti: un tono sopra il pannello.
// ============================================================
import QtQuick

Rectangle {
    id: root
    property int pad: 14
    default property alias content: inner.data
    property alias spacing: inner.spacing

    width: parent ? parent.width : 0
    height: implicitHeight
    implicitHeight: inner.implicitHeight + pad * 2
    radius: Ui.rCard
    color: Ui.fill

    Column {
        id: inner
        x: root.pad
        y: root.pad
        width: root.width - root.pad * 2
        spacing: 12
    }
}
