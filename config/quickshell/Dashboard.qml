// ============================================================
//  NEO — Dashboard.qml · control center: testata, schede, contenuto.
// ============================================================
import QtQuick

Panel {
    id: win
    name: "dash"
    panelWidth: 392

    // ---- testata ----
    Item {
        width: parent.width
        height: 44
        Column {
            x: 4
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Label { text: Sys.time; font.pixelSize: 24; font.weight: 700 }
            Label {
                text: (Ui.preview ? "neo" : Sys.host) + " · " + I18n.uptime(Sys.uptimeSec)
                font.pixelSize: 12
                dim: true
            }
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            IconBtn { icon: "󰌾"; onClicked: { Ui.closeAll(); Ui.exec("loginctl lock-session"); } }
            IconBtn { icon: "󰐥"; danger: true; onClicked: Ui.togglePower() }
        }
    }

    // ---- schede: il cursore scorre sotto l'etichetta attiva ----
    Rectangle {
        id: tabs
        readonly property var labels: [I18n.t("dash.tab.controls"), I18n.t("dash.tab.media"),
                                       I18n.t("dash.tab.system"), I18n.t("dash.tab.notifications")]
        readonly property real cell: (width - 8) / labels.length
        width: parent.width
        height: 40
        radius: 20
        color: Ui.fill

        Rectangle {
            x: 4 + tabs.cell * Ui.dashTab
            y: 4
            width: tabs.cell
            height: 32
            radius: 16
            color: Ui.glass(Theme.on_surface, 0.14)
            Behavior on x { NumberAnimation { duration: Ui.durMove; easing.type: Easing.OutCubic } }
        }
        Repeater {
            model: tabs.labels
            delegate: Label {
                required property int index
                required property string modelData
                x: 4 + tabs.cell * index
                width: tabs.cell
                height: 40
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: modelData
                font.pixelSize: 12
                font.weight: 600
                dim: Ui.dashTab !== index
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Ui.dashTab = parent.index
                }
            }
        }
    }

    TabControls { visible: Ui.dashTab === 0; width: parent.width }
    TabMedia { visible: Ui.dashTab === 1; width: parent.width }
    TabSystem { visible: Ui.dashTab === 2; width: parent.width }
    TabNotifications { visible: Ui.dashTab === 3; width: parent.width }
}
