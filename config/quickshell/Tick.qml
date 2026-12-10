// ============================================================
//  NEO — Tick.qml · tacca di stato: firma dell'elemento attivo.
// ============================================================
import QtQuick
import Quickshell

Rectangle {
    property bool vertical: false
    width: vertical ? 2 : 10
    height: vertical ? 10 : 2
    radius: 1
    color: Theme.accent
}
