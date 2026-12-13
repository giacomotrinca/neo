// ============================================================
//  NEO — DeviceRow.qml · riga di una rete Wi-Fi o di un dispositivo.
//  In hover dice cosa farà il clic e mostra il cestino, se rimovibile.
// ============================================================
import QtQuick

Rectangle {
    id: root
    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property string action: ""          // descrizione del clic, in hover
    property string trailing: ""
    property bool trailingIcon: false
    property bool connected: false
    property bool busy: false
    property bool current: false        // selezione da tastiera
    property bool removable: false
    readonly property bool focused: hover.hovered || current
    signal clicked()
    signal removed()

    width: parent ? parent.width : 0
    height: 52
    radius: Ui.rControl + 4
    color: focused ? Ui.fillHover : (connected ? Ui.fill : "transparent")
    Behavior on color { ColorAnimation { duration: Ui.durFast } }

    // HoverHandler e non MouseArea: resta attivo anche sopra il cestino
    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    Rectangle {
        id: badge
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 36
        height: 36
        radius: 18
        color: root.connected ? Theme.accent : Ui.fill
        Glyph {
            anchors.centerIn: parent
            text: root.icon
            color: root.connected ? Theme.on_accent : Theme.on_surface
        }
        SequentialAnimation on opacity {
            running: root.busy && root.visible
            loops: Animation.Infinite
            onStopped: badge.opacity = 1
            NumberAnimation { to: 0.35; duration: 500; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1; duration: 500; easing.type: Easing.InOutSine }
        }
    }
    Column {
        anchors.left: badge.right
        anchors.leftMargin: 12
        anchors.right: tail.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1
        Label { width: parent.width; text: root.title; font.weight: 500 }
        Label {
            width: parent.width
            visible: text !== ""
            text: trash.armed ? I18n.t("common.confirmRemove")
                : (root.focused && !root.busy && root.action !== "" ? root.action : root.subtitle)
            font.pixelSize: 11
            color: trash.armed ? Theme.danger : Theme.on_surface_variant
        }
    }
    Row {
        id: tail
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: text !== "" && !trash.visible
            rightPadding: 4
            text: root.trailing
            font.family: root.trailingIcon ? Ui.mono : Ui.sans
            font.features: Ui.tabular
            font.pixelSize: 12
            color: Theme.on_surface_variant
        }
        IconBtn {
            id: trash
            visible: root.removable && (root.focused || armed)
            width: 32
            height: 32
            filled: false
            danger: true
            confirm: true
            icon: "󰩺"
            onClicked: root.removed()
        }
    }
}
