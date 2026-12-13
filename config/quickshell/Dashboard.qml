// ============================================================
//  NEO — Dashboard.qml · control center: testata, schede, contenuto.
//  Tastiera: frecce o Tab per cambiare scheda, 1-4 per saltarci.
// ============================================================
import QtQuick

Panel {
    id: win
    name: "dash"
    panelWidth: 392

    onKeyPressed: (e) => {
        if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) Ui.dashTab = (Ui.dashTab + 1) % 4;
        else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backtab) Ui.dashTab = (Ui.dashTab + 3) % 4;
        else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_4) Ui.dashTab = e.key - Qt.Key_1;
        else if (e.key === Qt.Key_Space && Ui.dashTab === 1) Media.toggle();
        else return;
        e.accepted = true;
    }

    // ---- testata ----
    Item {
        width: parent.width
        height: 40
        Column {
            x: 4
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Label { text: Ui.preview ? "neo" : Sys.host; font.pixelSize: 16; font.weight: 600 }
            Label { text: I18n.t("dash.uptime", I18n.uptime(Sys.uptimeSec)); font.pixelSize: 12; dim: true }
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            IconBtn { icon: "󰌾"; onClicked: { Ui.closeAll(); Ui.lock(); } }
            IconBtn { icon: "󰐥"; danger: true; onClicked: Ui.togglePower() }
        }
    }

    Segmented {
        labels: [I18n.t("dash.tab.controls"), I18n.t("dash.tab.media"),
                 I18n.t("dash.tab.system"), I18n.t("dash.tab.notifications")]
        current: Ui.dashTab
        dotIndex: Sys.unread > 0 ? 3 : -1
        onSelected: (i) => Ui.dashTab = i
    }

    TabControls { visible: Ui.dashTab === 0; width: parent.width }
    TabMedia { visible: Ui.dashTab === 1; width: parent.width }
    TabSystem { visible: Ui.dashTab === 2; width: parent.width }
    TabNotifications { visible: Ui.dashTab === 3; width: parent.width }
}
