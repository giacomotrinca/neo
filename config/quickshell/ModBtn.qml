// ============================================================
//  NEO — ModBtn.qml · modulo della barra (icona + label).
// ============================================================
import QtQuick

Item {
    id: root
    property string icon: ""
    property string label: ""
    property bool active: false         // pannello aperto
    property bool alert: false          // stato da segnalare
    property bool dot: false            // qualcosa di nuovo
    property color alertColor: Theme.warning
    property int maxLabelWidth: 0
    property string tip: ""
    property alias wheelCooldown: wheel.cooldown
    signal clicked()
    signal rightClicked()
    signal scrolled(int dir)

    implicitWidth: Math.max(28, row.implicitWidth + 18)
    implicitHeight: 28
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined

    WheelSteps { id: wheel; onStep: (dir) => root.scrolled(dir) }

    // il suggerimento aperto segue il valore (es. volume con la rotella)
    onTipChanged: if (mouse.containsMouse && Ui.tipVisible) Ui.showTip(root, root.tip)

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.active ? Ui.glass(Theme.on_surface, 0.16)
             : (mouse.containsMouse ? Ui.fillHover : "transparent")
        Behavior on color { ColorAnimation { duration: Ui.durFast } }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6
        Glyph {
            id: glyph
            visible: root.icon !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            font.pixelSize: 15
            color: root.alert ? root.alertColor : Theme.on_surface
            Rectangle {
                visible: root.dot
                x: parent.width - 4
                y: 1
                width: 7
                height: 7
                radius: 4
                color: Theme.accent
            }
        }
        Label {
            visible: root.label !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            font.pixelSize: 12
            font.weight: 500
            color: root.alert ? root.alertColor : Theme.on_surface
            width: root.maxLabelWidth > 0 ? Math.min(implicitWidth, root.maxLabelWidth) : implicitWidth
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (m) => {
            if (m.button === Qt.RightButton) root.rightClicked();
            else root.clicked();
        }
        onEntered: Ui.showTip(root, root.tip)
        onExited: Ui.hideTip()
        onWheel: (w) => wheel.feed(w.angleDelta.y)
    }
}
