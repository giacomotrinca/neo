// ============================================================
//  NEO — Segmented.qml · scelta fra voci affiancate.
//  Il cursore scorre sotto l'etichetta attiva.
// ============================================================
import QtQuick

Rectangle {
    id: root
    property var labels: []
    property var icons: []          // opzionale, una per etichetta
    property int current: 0
    property int dotIndex: -1       // voce con qualcosa di nuovo
    signal selected(int index)

    readonly property real cell: labels.length > 0 ? (width - 8) / labels.length : 0

    width: parent ? parent.width : 0
    height: 40
    radius: height / 2
    color: Ui.fill

    Rectangle {
        visible: root.current >= 0
        x: 4 + root.cell * root.current
        y: 4
        width: root.cell
        height: root.height - 8
        radius: height / 2
        color: Ui.glass(Theme.on_surface, 0.14)
        Behavior on x { NumberAnimation { duration: Ui.durMove; easing.type: Easing.OutCubic } }
    }
    Repeater {
        model: root.labels
        delegate: Item {
            id: seg
            required property int index
            required property string modelData
            readonly property bool active: root.current === index
            x: 4 + root.cell * index
            width: root.cell
            height: root.height

            Row {
                anchors.centerIn: parent
                spacing: 6
                Glyph {
                    visible: text !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.icons[seg.index] || ""
                    font.pixelSize: 14
                    color: caption.color
                }
                Label {
                    id: caption
                    anchors.verticalCenter: parent.verticalCenter
                    text: seg.modelData
                    font.pixelSize: 12
                    font.weight: 600
                    dim: !seg.active && !segMouse.containsMouse
                    Behavior on color { ColorAnimation { duration: Ui.durFast } }
                }
            }
            Rectangle {
                visible: root.dotIndex === seg.index && !seg.active
                anchors.right: parent.right
                anchors.rightMargin: 4
                y: 8
                width: 6
                height: 6
                radius: 3
                color: Theme.accent
            }
            MouseArea {
                id: segMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.selected(seg.index)
            }
        }
    }
}
