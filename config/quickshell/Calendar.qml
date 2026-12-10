// ============================================================
//  NEO — Calendar.qml · calendario popup (clic sull'orologio).
// ============================================================
import QtQuick
import Quickshell

PanelWindow {
    id: win
    visible: Ui.calOpen
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    anchors.top: true
    anchors.left: true
    anchors.right: true
    margins.top: 52
    implicitHeight: surface.implicitHeight

    property date today: new Date()
    property int y: today.getFullYear()
    property int m: today.getMonth()

    function cap(s) {
        s = String(s);
        return s.length > 0 ? s.charAt(0).toUpperCase() + s.slice(1) : s;
    }
    function monthTitle() {
        return cap(I18n.qtLocale.toString(new Date(y, m, 1), "MMMM yyyy"));
    }
    function dowName(i) {
        return cap(I18n.qtLocale.dayName(i + 1, Locale.ShortFormat));
    }

    function daysInMonth() { return new Date(y, m + 1, 0).getDate(); }
    function firstWeekday() { return (new Date(y, m, 1).getDay() + 6) % 7; } // Lunedì = 0
    function prev() { if (m === 0) { m = 11; y--; } else { m--; } }
    function next() { if (m === 11) { m = 0; y++; } else { m++; } }
    function isToday(d) { return d === today.getDate() && m === today.getMonth() && y === today.getFullYear(); }

    onVisibleChanged: {
        if (visible) {
            var n = new Date();
            today = n;
            y = n.getFullYear();
            m = n.getMonth();
        }
    }

    component NavBtn: Rectangle {
        id: root
        property string icon: ""
        signal clicked()
        width: 28
        height: 28
        radius: 8
        color: hover.containsMouse ? Ui.glass(Theme.on_surface, 0.05) : "transparent"
        Behavior on color { ColorAnimation { duration: Ui.durFast } }

        MouseArea {
            id: hover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
        Text {
            anchors.centerIn: parent
            text: root.icon
            font.family: Ui.mono
            font.pixelSize: 15
            color: Theme.on_surface_variant
        }
    }

    Surface {
        id: surface
        width: 300
        height: win.implicitHeight
        anchors.horizontalCenter: parent.horizontalCenter
        y: win.visible ? 0 : -6
        opacity: win.visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Ui.durPanel; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: Ui.durPanel; easing.type: Easing.OutCubic } }

        Item {
            width: parent.width
            height: 28

            NavBtn {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                icon: "󰅁"
                onClicked: win.prev()
            }
            Text {
                anchors.centerIn: parent
                text: win.monthTitle()
                font.family: Ui.sans
                font.pixelSize: 13
                font.weight: 500
                color: Theme.on_surface
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { win.y = win.today.getFullYear(); win.m = win.today.getMonth(); }
                }
            }
            NavBtn {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                icon: "󰅂"
                onClicked: win.next()
            }
        }

        Row {
            width: parent.width
            height: 20
            Repeater {
                model: 7
                delegate: Text {
                    width: parent.width / 7
                    horizontalAlignment: Text.AlignHCenter
                    text: win.dowName(index)
                    font.family: Ui.sans
                    font.pixelSize: 11
                    color: Theme.on_surface_variant
                }
            }
        }

        Grid {
            id: cal
            width: parent.width
            columns: 7
            spacing: 4
            Repeater {
                model: 42
                delegate: Rectangle {
                    property int day: index - win.firstWeekday() + 1
                    property bool inMonth: day >= 1 && day <= win.daysInMonth()
                    width: (cal.width - 6 * cal.spacing) / 7
                    height: 32
                    radius: 8
                    color: "transparent"
                    Text {
                        text: inMonth ? String(day) : ""
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -1
                        font.family: Ui.mono
                        font.pixelSize: 12
                        font.weight: inMonth && win.isToday(day) ? 500 : 400
                        color: inMonth && win.isToday(day) ? Theme.accent
                             : (inMonth ? Theme.on_surface : "transparent")
                    }
                    Tick {
                        visible: inMonth && win.isToday(day)
                        width: 4
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 3
                    }
                }
            }
        }
    }
}
