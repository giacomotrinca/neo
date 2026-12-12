// ============================================================
//  NEO — LevelSlider.qml · cursore pieno con icona (volume, luminosità).
//  Come Slide: emette moved() solo sul gesto dell'utente.
// ============================================================
import QtQuick
import Quickshell.Widgets

ClippingRectangle {
    id: root
    property string icon: ""
    property int value: 0
    property bool muted: false
    property int step: 5
    signal moved(int v)
    signal iconClicked()

    readonly property real frac: Math.max(0, Math.min(1, value / 100))

    width: parent ? parent.width : 0
    height: 44
    radius: height / 2
    color: Ui.fill

    Rectangle {
        // il minimo lascia sempre un tondo pieno attorno all'icona
        width: root.height + (root.width - root.height) * root.frac
        height: parent.height
        radius: height / 2
        color: root.muted ? Ui.glass(Theme.on_surface, 0.22) : Theme.on_surface
        Behavior on width { enabled: !mouse.pressed; NumberAnimation { duration: Ui.durFast; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: Ui.durFast } }
    }
    Label {
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: root.value + "%"
        font.pixelSize: 12
        font.weight: 600
        // sopra la parte piena il testo diventa scuro
        color: root.frac > 0.93 && !root.muted ? Theme.on_accent : Theme.on_surface
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        function apply(mx) {
            var f = (mx - root.height / 2) / (root.width - root.height);
            var v = Math.round(Math.max(0, Math.min(1, f)) * 100);
            if (v !== root.value) root.moved(v);
        }
        onPressed: (m) => apply(m.x)
        onPositionChanged: (m) => { if (pressed) apply(m.x); }
        onWheel: (w) => root.moved(Math.max(0, Math.min(100, root.value + (w.angleDelta.y > 0 ? root.step : -root.step))))
    }
    Glyph {
        width: root.height
        height: root.height
        text: root.icon
        font.pixelSize: 18
        color: root.muted ? Theme.on_surface : Theme.on_accent
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.iconClicked()
        }
    }
}
