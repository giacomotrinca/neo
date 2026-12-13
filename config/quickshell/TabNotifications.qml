// ============================================================
//  NEO — TabNotifications.qml · cronologia di dunst.
//  Clic su una notifica: testo intero. La × la toglie.
// ============================================================
import QtQuick
import Quickshell
import Quickshell.Widgets

Column {
    id: root
    spacing: 10

    Item {
        visible: Sys.notifCount > 0
        width: parent.width
        height: 28
        Label {
            x: 4
            anchors.verticalCenter: parent.verticalCenter
            text: (Sys.notifCount === 1 ? I18n.t("dash.notif.one") : I18n.t("dash.notif.many", Sys.notifCount))
                  + (Sys.dnd ? " · " + I18n.t("dash.dnd") : "")
            font.pixelSize: 12
            dim: true
        }
        Rectangle {
            anchors.right: parent.right
            width: clear.implicitWidth + 24
            height: 28
            radius: 14
            color: clearMouse.containsMouse ? Ui.fillHover : Ui.fill
            Behavior on color { ColorAnimation { duration: Ui.durFast } }
            Label { id: clear; anchors.centerIn: parent; text: I18n.t("dash.notif.clear"); font.pixelSize: 12; font.weight: 500 }
            MouseArea {
                id: clearMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Sys.clearNotifications()
            }
        }
    }

    ListView {
        width: parent.width
        height: Math.min(contentHeight, 480)
        visible: count > 0
        // le righe già a schermo sopravvivono agli aggiornamenti
        model: ScriptModel { values: Sys.notifications; objectProp: "id" }
        spacing: 8
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        delegate: Rectangle {
            id: item
            required property var modelData
            property bool expanded: false
            readonly property bool critical: String(modelData.urgency).toUpperCase() === "CRITICAL"
            readonly property string age: I18n.ago(modelData.at, Sys.now)

            width: ListView.view.width
            height: Math.max(body.implicitHeight, 32) + 24
            radius: Ui.rCard
            color: hover.hovered ? Ui.fillHover : Ui.fill
            Behavior on color { ColorAnimation { duration: Ui.durFast } }

            HoverHandler { id: hover }
            MouseArea { anchors.fill: parent; onClicked: item.expanded = !item.expanded }

            Item {
                id: pic
                x: 14
                y: 14
                width: 28
                height: 28
                IconImage {
                    id: img
                    anchors.fill: parent
                    visible: status === Image.Ready
                    source: item.modelData.icon !== "" ? "file://" + item.modelData.icon : ""
                    asynchronous: true
                }
                Glyph {
                    visible: !img.visible
                    anchors.centerIn: parent
                    text: "󰂚"
                    font.pixelSize: 18
                    color: item.critical ? Theme.danger : Theme.on_surface_variant
                }
            }
            Column {
                id: body
                anchors.left: pic.right
                anchors.leftMargin: 12
                anchors.right: parent.right
                anchors.rightMargin: 14
                y: 12
                spacing: 2
                Item {
                    width: parent.width
                    height: summary.implicitHeight
                    Label {
                        id: summary
                        width: parent.width - age.implicitWidth - 12
                        text: item.modelData.summary || item.modelData.appname
                        font.weight: 600
                        color: item.critical ? Theme.danger : Theme.on_surface
                    }
                    Label {
                        id: age
                        anchors.right: parent.right
                        visible: !hover.hovered
                        text: item.age
                        font.pixelSize: 11
                        dim: true
                    }
                }
                Label {
                    width: parent.width
                    visible: text !== ""
                    text: item.modelData.body
                    font.pixelSize: 12
                    dim: true
                    wrapMode: Text.Wrap
                    maximumLineCount: item.expanded ? 30 : 2
                }
            }
            IconBtn {
                visible: hover.hovered
                anchors.right: parent.right
                anchors.rightMargin: 8
                y: 7
                width: 26
                height: 26
                iconSize: 14
                filled: false
                icon: "󰅖"
                onClicked: Sys.dismissNotification(item.modelData.id)
            }
        }
    }

    EmptyState {
        visible: Sys.notifCount === 0
        icon: Sys.dnd ? "󰂛" : "󰂚"
        text: I18n.t("dash.notif.none")
    }
}
