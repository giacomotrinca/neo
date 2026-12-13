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

    WheelSteps { id: wheel; onStep: (dir) => root.moved(Math.max(0, Math.min(100, root.value + dir * root.step))) }

    component Value: Label {
        width: root.width - 16
        height: root.height
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: root.value + "%"
        font.pixelSize: 12
        font.weight: 600
    }

    Value {}
    Rectangle {
        // il minimo lascia sempre un tondo pieno attorno all'icona
        width: root.height + (root.width - root.height) * root.frac
        height: parent.height
        radius: height / 2
        clip: true
        color: root.muted ? Qt.tint(Theme.surface, Ui.glass(Theme.on_surface, 0.26)) : Theme.on_surface
        Behavior on width { enabled: !mouse.pressed; NumberAnimation { duration: Ui.durFast; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: Ui.durFast } }
        // copia scura della percentuale, visibile solo dove arriva il pieno
        Value { color: root.muted ? Theme.on_surface : Theme.on_accent }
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
        onWheel: (w) => wheel.feed(w.angleDelta.y)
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
