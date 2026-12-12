// ============================================================
//  NEO — Calendar.qml · data, meteo e mese (clic sull'orologio).
// ============================================================
import QtQuick

Panel {
    id: win
    name: "cal"
    panelWidth: 336
    centered: true

    property date today: new Date()
    // non "y"/"m": sarebbero facili da confondere con la geometria
    property int viewYear: today.getFullYear()
    property int viewMonth: today.getMonth()
    readonly property int daysInMonth: new Date(viewYear, viewMonth + 1, 0).getDate()
    readonly property int firstWeekday: (new Date(viewYear, viewMonth, 1).getDay() + 6) % 7   // lunedì = 0
    readonly property int weeks: Math.ceil((firstWeekday + daysInMonth) / 7)

    function cap(s) {
        s = String(s);
        return s.length > 0 ? s.charAt(0).toUpperCase() + s.slice(1) : s;
    }
    function shift(n) {
        var d = new Date(viewYear, viewMonth + n, 1);
        viewYear = d.getFullYear();
        viewMonth = d.getMonth();
    }
    function reset() {
        today = new Date();
        viewYear = today.getFullYear();
        viewMonth = today.getMonth();
    }
    function isToday(d) {
        return d === today.getDate() && viewMonth === today.getMonth() && viewYear === today.getFullYear();
    }
    onVisibleChanged: if (visible) reset()

    // ---- oggi e meteo ----
    Item {
        width: parent.width
        height: 48
        Column {
            x: 4
            anchors.verticalCenter: parent.verticalCenter
            Label { text: win.cap(I18n.qtLocale.toString(win.today, "dddd")); font.pixelSize: 12; dim: true }
            Label { text: I18n.qtLocale.toString(win.today, "d MMMM"); font.pixelSize: 22; font.weight: 600 }
        }
        Column {
            visible: isFinite(parseFloat(Sys.weatherTemp))
            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Row {
                anchors.right: parent.right
                spacing: 6
                Glyph { text: Sys.weatherIcon; font.pixelSize: 17; anchors.verticalCenter: parent.verticalCenter }
                Label { text: Math.round(parseFloat(Sys.weatherTemp)) + "°"; font.pixelSize: 17; font.weight: 600 }
            }
            Label {
                anchors.right: parent.right
                width: Math.min(implicitWidth, 130)
                text: Sys.weatherDesc
                font.pixelSize: 11
                dim: true
            }
        }
    }

    Card {
        spacing: 8

        Item {
            width: parent.width
            height: 30
            Label {
                x: 6
                anchors.verticalCenter: parent.verticalCenter
                text: win.cap(I18n.qtLocale.toString(new Date(win.viewYear, win.viewMonth, 1), "MMMM yyyy"))
                font.weight: 600
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.reset()
                }
            }
            Row {
                anchors.right: parent.right
                spacing: 4
                IconBtn { width: 30; height: 30; filled: false; icon: "󰅁"; onClicked: win.shift(-1) }
                IconBtn { width: 30; height: 30; filled: false; icon: "󰅂"; onClicked: win.shift(1) }
            }
        }

        Grid {
            id: cal
            readonly property real cell: width / 7
            width: parent.width
            columns: 7

            Repeater {
                model: 7
                delegate: Label {
                    required property int index
                    width: cal.cell
                    height: 24
                    horizontalAlignment: Text.AlignHCenter
                    text: win.cap(I18n.qtLocale.dayName(index + 1, Locale.ShortFormat))
                    font.pixelSize: 11
                    dim: true
                }
            }
            Repeater {
                model: win.weeks * 7
                delegate: Item {
                    id: dayCell
                    required property int index
                    readonly property int day: index - win.firstWeekday + 1
                    readonly property bool inMonth: day >= 1 && day <= win.daysInMonth
                    readonly property bool current: inMonth && win.isToday(day)
                    width: cal.cell
                    height: 36
                    Rectangle {
                        visible: dayCell.current
                        anchors.centerIn: parent
                        width: 32
                        height: 32
                        radius: 16
                        color: Theme.accent
                    }
                    Label {
                        anchors.centerIn: parent
                        visible: dayCell.inMonth
                        text: dayCell.day
                        font.weight: dayCell.current ? 700 : 400
                        color: dayCell.current ? Theme.on_accent
                             : (dayCell.index % 7 > 4 ? Theme.on_surface_variant : Theme.on_surface)
                    }
                }
            }
        }
    }
}
