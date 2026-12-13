// ============================================================
//  NEO — Panel.qml · finestra a comparsa sotto la barra.
//  Si apre sotto il pulsante che l'ha chiamata e si chiude con Esc o con
//  un clic fuori. L'animazione di entrata e uscita è di Hyprland
//  (layer rule "neo-panel").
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
    signal keyPressed(var event)

    // riporta la tastiera al pannello (es. dopo un campo di testo)
    function refocus() { surface.forceActiveFocus(); }

    visible: Ui.openPanel === name
    screen: Ui.panelScreen ?? Quickshell.screens[0]
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "neo-panel"
    // OnDemand: serve per la tastiera e per il campo password del Wi-Fi.
    focusable: true
    onVisibleChanged: if (visible) refocus()

    anchors.top: true
    anchors.right: !centered
    margins.top: 52
    margins.right: {
        if (centered) return 0;
        var sw = screen ? screen.width : 1920;
        if (Ui.anchorX < 0) return 12;
        return Math.round(Math.max(12, Math.min(sw - panelWidth - 12, sw - Ui.anchorX - panelWidth / 2)));
    }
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
        Keys.onPressed: (e) => root.keyPressed(e)
    }
}
