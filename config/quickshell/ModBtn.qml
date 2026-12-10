// ============================================================
//  NEO — ModBtn.qml · pulsante di modulo della barra (icona + label).
// ============================================================
import QtQuick
import QtQuick.Layouts
import Quickshell

Item {
    id: root
    property string icon: ""
    property string label: ""
    property bool mono: false
    property bool active: false
    property color accent: Theme.accent
    property int iconSize: 16
    property int maxLabelWidth: 0
    property string tip: ""
    signal clicked()
    signal rightClicked()
    signal scrolled(int delta)

    implicitWidth: row.implicitWidth + 16
    implicitHeight: 32

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: mouse.containsMouse ? Ui.glass(Theme.on_surface, 0.06) : "transparent"
        Behavior on color { ColorAnimation { duration: Ui.durFast } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => {
            if (mouse.button === Qt.RightButton) root.rightClicked();
            else root.clicked();
        }
        onEntered: { if (root.tip !== "") { Ui.tip = root.tip; Ui.tipVisible = true; } }
        onExited: Ui.tipVisible = false
        onWheel: (wheel) => root.scrolled(wheel.angleDelta.y)
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Text {
            text: root.icon
            font.family: Ui.mono
            font.pixelSize: root.iconSize
            color: root.active || mouse.containsMouse ? root.accent : Theme.on_surface_variant
            Behavior on color { ColorAnimation { duration: Ui.durFast } }
            visible: root.icon !== ""
            Layout.alignment: Qt.AlignVCenter
        }
        Text {
            text: root.label
            font.family: root.mono ? Ui.mono : Ui.sans
            font.pixelSize: 12
            color: root.active ? root.accent
                 : (mouse.containsMouse ? Theme.on_surface : Theme.on_surface_variant)
            Behavior on color { ColorAnimation { duration: Ui.durFast } }
            visible: root.label !== ""
            elide: Text.ElideRight
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: root.maxLabelWidth > 0 ? Math.min(implicitWidth, root.maxLabelWidth) : implicitWidth
        }
    }
}
