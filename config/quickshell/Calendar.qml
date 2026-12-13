// ============================================================
//  NEO — Calendar.qml · data, meteo e mese (clic sull'orologio).
//  Frecce o rotella per cambiare mese, Home per tornare a oggi.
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
    readonly property int firstWeekday: (new Date(viewYear, viewMonth, 1).getDay() + 6) % 7   // lunedì = 0
    readonly property bool currentMonth: viewYear === today.getFullYear() && viewMonth === today.getMonth()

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
    // sempre sei settimane: il pannello non cambia altezza sfogliando i mesi
    function dateAt(i) { return new Date(viewYear, viewMonth, i - firstWeekday + 1); }

    WheelSteps { id: wheel; cooldown: 120; onStep: (dir) => win.shift(-dir) }
    onKeyPressed: (e) => {
        if (e.key === Qt.Key_Left) win.shift(-1);
        else if (e.key === Qt.Key_Right) win.shift(1);
        else if (e.key === Qt.Key_Up) win.shift(-12);
        else if (e.key === Qt.Key_Down) win.shift(12);
        else if (e.key === Qt.Key_Home) win.reset();
        else return;
        e.accepted = true;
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
        WheelHandler { onWheel: (e) => wheel.feed(e.angleDelta.y) }

        Item {
            width: parent.width
            height: 30
            Label {
                x: 6
                anchors.verticalCenter: parent.verticalCenter
                text: win.cap(I18n.qtLocale.toString(new Date(win.viewYear, win.viewMonth, 1), "MMMM yyyy"))
                font.weight: 600
            }
            Row {
                anchors.right: parent.right
                spacing: 4
                Rectangle {
                    visible: !win.currentMonth
                    anchors.verticalCenter: parent.verticalCenter
                    width: todayLabel.implicitWidth + 20
                    height: 26
                    radius: 13
                    color: todayMouse.containsMouse ? Ui.fillHover : Ui.fill
                    Label { id: todayLabel; anchors.centerIn: parent; text: I18n.t("cal.today"); font.pixelSize: 11; font.weight: 600 }
                    MouseArea {
                        id: todayMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.reset()
                    }
                }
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
                model: 42
                delegate: Item {
                    id: dayCell
                    required property int index
                    readonly property var date: win.dateAt(index)
                    readonly property bool inMonth: date.getMonth() === win.viewMonth
                    readonly property bool current: date.toDateString() === win.today.toDateString()
                    width: cal.cell
                    height: 34
                    Rectangle {
                        visible: dayCell.current
                        anchors.centerIn: parent
                        width: 30
                        height: 30
                        radius: 15
                        color: Theme.accent
                    }
                    Label {
                        anchors.centerIn: parent
                        opacity: dayCell.inMonth || dayCell.current ? 1 : 0.35
                        text: dayCell.date.getDate()
                        font.weight: dayCell.current ? 700 : 400
                        color: dayCell.current ? Theme.on_accent
                             : (dayCell.index % 7 > 4 ? Theme.on_surface_variant : Theme.on_surface)
                    }
                }
            }
        }
    }
}
