// ============================================================
//  NEO — PowerMenu.qml · menu di spegnimento.
//  Le azioni che chiudono la sessione chiedono un secondo clic.
//  Tastiera: frecce per scegliere, Invio per eseguire.
// ============================================================
import QtQuick

Panel {
    id: win
    name: "power"
    panelWidth: 264

    property int cursor: -1
    property int armed: -1

    readonly property var actions: [
        { icon: "󰌾",    label: "power.lock",     confirm: false, run: () => Ui.lock() },
        { icon: "󰖔", label: "power.suspend", confirm: false, run: () => Ui.exec("systemctl suspend") },
        { icon: "󰍃",  label: "power.logout",   confirm: true,  run: () => Ui.logout() },
        { icon: "󰜉", label: "power.reboot",   confirm: true,  run: () => Ui.exec("systemctl reboot") },
        { icon: "󰐥",   label: "power.shutdown", confirm: true,  run: () => Ui.exec("systemctl poweroff") }
    ]

    function trigger(i) {
        var a = actions[i];
        if (!a) return;
        if (a.confirm && armed !== i) { armed = i; return; }
        armed = -1;
        Ui.closeAll();
        a.run();
    }
    function move(step) {
        armed = -1;
        cursor = cursor < 0 ? (step > 0 ? 0 : actions.length - 1)
                            : (cursor + step + actions.length) % actions.length;
    }

    onVisibleChanged: { cursor = -1; armed = -1; }
    onKeyPressed: (e) => {
        if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) win.move(1);
        else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) win.move(-1);
        // tenere premuto Invio non deve confermare da solo
        else if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter) && !e.isAutoRepeat) win.trigger(win.cursor);
        else return;
        e.accepted = true;
    }

    Column {
        // le righe hanno già il loro margine interno
        x: -6
        width: parent.width + 12
        spacing: 2

        Repeater {
            model: win.actions.length
            delegate: Rectangle {
                id: row
                required property int index
                readonly property var act: win.actions[index]
                readonly property bool armed: win.armed === index
                readonly property bool danger: index === win.actions.length - 1 || armed
                width: parent.width
                height: 44
                radius: Ui.rControl + 4
                clip: true
                color: armed ? Ui.glass(Theme.danger, 0.14)
                     : (win.cursor === index ? Ui.fillHover : "transparent")
                Behavior on color { ColorAnimation { duration: Ui.durFast } }

                // il tempo per confermare si consuma a vista
                Rectangle {
                    id: fuse
                    height: parent.height
                    radius: parent.radius
                    visible: row.armed
                    color: Ui.glass(Theme.danger, 0.22)
                    NumberAnimation on width {
                        running: row.armed
                        from: row.width
                        to: 0
                        duration: 3000
                        onFinished: if (row.armed) win.armed = -1
                    }
                }
                Glyph {
                    id: glyph
                    x: 12
                    width: 20
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.act.icon
                    font.pixelSize: 18
                    color: row.danger ? Theme.danger : Theme.on_surface
                }
                Label {
                    anchors.left: glyph.right
                    anchors.leftMargin: 14
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.armed ? I18n.t("power.confirm") : I18n.t(row.act.label)
                    font.weight: 500
                    color: row.danger ? Theme.danger : Theme.on_surface
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: win.cursor = row.index
                    onExited: if (win.cursor === row.index) win.cursor = -1
                    onClicked: win.trigger(row.index)
                }
            }
        }
    }
}
