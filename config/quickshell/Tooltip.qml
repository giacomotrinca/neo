// ============================================================
//  NEO — Tooltip.qml · descrizione hover dei moduli della barra.
// ============================================================
import QtQuick
import Quickshell

PanelWindow {
    id: win
    visible: Ui.tipVisible && Ui.tip !== ""
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    focusable: false
    anchors.top: true
    anchors.left: true
    anchors.right: true
    margins.top: 50
    implicitHeight: 28

    Rectangle {
        id: pill
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        height: 24
        radius: 6
        color: Theme.surface_bright
        border.color: Ui.glass(Theme.on_surface, 0.08)
        border.width: 1
        width: label.implicitWidth + 24
        Text {
            id: label
            text: Ui.tip
            anchors.centerIn: parent
            font.family: Ui.sans
            font.pixelSize: 11
            color: Theme.on_surface
        }
    }
}
