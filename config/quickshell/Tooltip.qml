// ============================================================
//  NEO — Tooltip.qml · descrizione sotto l'elemento della barra.
// ============================================================
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win
    // piccolo ritardo: niente lampi attraversando la barra col mouse
    property bool armed: false
    visible: armed && Ui.tipVisible && Ui.tip !== "" && Ui.openPanel === ""
    screen: Ui.tipScreen ?? Quickshell.screens[0]
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "neo-tooltip"
    mask: Region {}
    anchors.top: true
    anchors.left: true
    margins.top: 50
    margins.left: Math.round(Math.max(12, Math.min((screen ? screen.width : 1920) - implicitWidth - 12,
                                                  Ui.tipX - implicitWidth / 2)))
    implicitWidth: Math.ceil(label.implicitWidth) + 24
    implicitHeight: 28

    Timer { id: delay; interval: 350; onTriggered: win.armed = true }
    Connections {
        target: Ui
        function onTipVisibleChanged() {
            if (Ui.tipVisible) delay.restart();
            else { delay.stop(); win.armed = false; }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.surface_bright
        Label {
            id: label
            anchors.centerIn: parent
            text: Ui.tip
            font.pixelSize: 11
            font.weight: 500
        }
    }
}
