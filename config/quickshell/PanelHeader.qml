// ============================================================
//  NEO — PanelHeader.qml · titolo, sottotitolo, azione e interruttore.
// ============================================================
import QtQuick

Item {
    id: root
    property string title: ""
    property string subtitle: ""
    property color subtitleColor: Theme.on_surface_variant
    property bool busy: false           // l'icona di ricerca ruota
    property bool switchChecked: false
    signal searchClicked()
    signal switched(bool next)

    width: parent ? parent.width : 0
    height: 40

    // solo se il pannello è stato aperto dal control center
    IconBtn {
        id: back
        visible: Ui.returnTo !== ""
        anchors.verticalCenter: parent.verticalCenter
        width: 32
        height: 32
        icon: "󰅁"
        onClicked: Ui.goBack()
    }
    Column {
        anchors.left: parent.left
        anchors.leftMargin: back.visible ? 44 : 4
        anchors.right: actions.left
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1
        Label {
            width: parent.width
            text: root.title
            font.pixelSize: 16
            font.weight: 600
        }
        Label {
            width: parent.width
            visible: text !== ""
            text: root.subtitle
            font.pixelSize: 12
            color: root.subtitleColor
        }
    }
    Row {
        id: actions
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10
        IconBtn {
            id: search
            visible: root.switchChecked
            anchors.verticalCenter: parent.verticalCenter
            width: 32
            height: 32
            icon: "󰑐"
            onClicked: root.searchClicked()
            RotationAnimation on rotation {
                running: root.busy && root.visible
                loops: Animation.Infinite
                from: 0
                to: 360
                duration: 1100
                onStopped: search.rotation = 0
            }
        }
        Toggle {
            anchors.verticalCenter: parent.verticalCenter
            checked: root.switchChecked
            onToggled: (next) => root.switched(next)
        }
    }
}
