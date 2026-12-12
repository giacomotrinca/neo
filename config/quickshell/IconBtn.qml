// ============================================================
//  NEO — IconBtn.qml · pulsante tondo con sola icona.
// ============================================================
import QtQuick

Rectangle {
    id: root
    property string icon: ""
    property int iconSize: 16
    property bool filled: true      // false: sfondo solo in hover
    property bool primary: false    // accent pieno
    property bool danger: false
    signal clicked()

    width: 36
    height: 36
    radius: height / 2
    opacity: enabled ? 1 : 0.35
    scale: mouse.pressed ? 0.92 : 1
    color: primary ? (mouse.containsMouse ? Qt.lighter(Theme.accent, 1.12) : Theme.accent)
         : mouse.containsMouse ? Ui.fillHover
         : (filled ? Ui.fill : "transparent")
    Behavior on color { ColorAnimation { duration: Ui.durFast } }
    Behavior on scale { NumberAnimation { duration: Ui.durFast; easing.type: Easing.OutCubic } }

    Glyph {
        anchors.centerIn: parent
        text: root.icon
        font.pixelSize: root.iconSize
        color: root.primary ? Theme.on_accent
             : (root.danger && mouse.containsMouse ? Theme.danger : Theme.on_surface)
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
