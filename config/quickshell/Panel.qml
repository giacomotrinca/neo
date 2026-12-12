// ============================================================
//  NEO — Panel.qml · finestra a comparsa sotto la barra.
//  Si chiude con Esc o con un clic fuori. L'animazione di entrata e
//  uscita è di Hyprland (layer rule "neo-panel").
// ============================================================
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

PanelWindow {
    id: root
    required property string name
    property int panelWidth: 360
    property bool centered: false
    default property alias content: surface.content

    visible: Ui.openPanel === name
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "neo-panel"
    // OnDemand: serve per Esc e per il campo password del Wi-Fi.
    focusable: true

    anchors.top: true
    anchors.right: !centered
    margins.top: 52
    margins.right: centered ? 0 : 12
    implicitWidth: panelWidth
    implicitHeight: surface.implicitHeight

    HyprlandFocusGrab {
        active: root.visible
        windows: [root].concat(Ui.barWindows)
        // passando da un pannello all'altro openPanel è già cambiato
        onCleared: if (Ui.openPanel === root.name) Ui.closeAll()
    }

    Surface {
        id: surface
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Ui.closeAll()
    }
}
