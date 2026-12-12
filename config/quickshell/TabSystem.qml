// ============================================================
//  NEO — TabSystem.qml · carico, profili hardware e macchina.
// ============================================================
import QtQuick

Column {
    id: root
    spacing: 12

    readonly property bool msiEc: ["unknown", "n/a", "…"].indexOf(Sys.shiftMode) < 0

    function temp(v) {
        var n = parseInt(v) || 0;
        return n > 0 ? n + "°" : "";
    }
    function fmtRate(b) {
        if (b >= 1048576) return (b / 1048576).toFixed(1) + " MB/s";
        if (b >= 1024) return Math.round(b / 1024) + " kB/s";
        return b + " B/s";
    }

    // Rosso solo in allarme: temperatura da 80° in su.
    component Meter: Rectangle {
        id: meter
        property string label: ""
        property int pct: 0
        property string meta: ""
        property bool off: false
        readonly property bool hot: (parseInt(meta) || 0) >= 80

        width: (parent.width - parent.spacing) / 2
        height: 88
        radius: Ui.rCard
        color: Ui.fill

        Label { x: 14; y: 12; text: meter.label; font.pixelSize: 12; dim: true }
        Label {
            anchors.right: parent.right
            anchors.rightMargin: 14
            y: 12
            text: meter.meta
            font.pixelSize: 12
            font.weight: 600
            color: meter.hot ? Theme.danger : Theme.on_surface_variant
        }
        Label {
            x: 14
            y: 32
            text: meter.off ? I18n.t("common.off") : meter.pct + "%"
            font.pixelSize: 24
            font.weight: 600
            dim: meter.off
        }
        Rectangle {
            id: track
            x: 14
            y: parent.height - 18
            width: parent.width - 28
            height: 4
            radius: 2
            color: Ui.glass(Theme.on_surface, 0.12)
            Rectangle {
                width: track.width * Math.max(0, Math.min(100, meter.off ? 0 : meter.pct)) / 100
                height: parent.height
                radius: 2
                color: meter.hot ? Theme.danger : Theme.on_surface
                Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
            }
        }
    }

    // Ogni clic passa al valore successivo.
    component Mode: Rectangle {
        id: mode
        property string icon: ""
        property string label: ""
        property string value: ""
        property string script: ""
        width: parent.width
        height: 42
        radius: Ui.rControl
        color: modeMouse.containsMouse ? Ui.fillHover : "transparent"
        Behavior on color { ColorAnimation { duration: Ui.durFast } }

        Glyph { x: 10; width: 20; anchors.verticalCenter: parent.verticalCenter; text: mode.icon; font.pixelSize: 17 }
        Label { x: 42; anchors.verticalCenter: parent.verticalCenter; text: mode.label }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            Label { anchors.verticalCenter: parent.verticalCenter; text: mode.value; font.weight: 600 }
            Glyph { anchors.verticalCenter: parent.verticalCenter; text: "󰑖"; font.pixelSize: 13 }
        }
        MouseArea {
            id: modeMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: { Ui.exec(Sys.scriptDir + "/" + mode.script); Sys.refreshModes(); }
        }
    }

    component Info: Item {
        property alias label: key.text
        property alias value: val.text
        width: parent.width
        height: 16
        Label { id: key; font.pixelSize: 12; dim: true }
        Label {
            id: val
            anchors.right: parent.right
            width: Math.min(implicitWidth, parent.width - 80)
            font.pixelSize: 12
        }
    }

    Grid {
        width: parent.width
        columns: 2
        spacing: 8
        Meter { label: I18n.t("dash.perf.cpu"); pct: parseInt(Sys.cpu) || 0; meta: root.temp(Sys.cpuTemp) }
        Meter { label: I18n.t("dash.perf.ram"); pct: parseInt(Sys.mem) || 0 }
        Meter { label: I18n.t("dash.perf.igpu"); pct: parseInt(Sys.gpu) || 0; meta: root.temp(Sys.gpuTemp) }
        Meter {
            label: I18n.t("dash.perf.nvidia")
            off: Sys.nvidiaOff
            pct: parseInt(Sys.nvidiaUtil) || 0
            meta: off ? "" : root.temp(Sys.nvidiaTemp)
        }
    }

    Card {
        pad: 6
        spacing: 0
        Mode { icon: "󰓅"; label: I18n.t("dash.mode.cpu"); value: Sys.cpuProfile; script: "cpu_profile_cycle.sh" }
        Mode { icon: "󱐋"; label: I18n.t("dash.mode.shift"); value: Sys.shiftMode; script: "shift_mode_cycle.sh"; visible: root.msiEc }
        Mode { icon: "󰈐"; label: I18n.t("dash.mode.fan"); value: Sys.fanMode; script: "fan_mode_cycle.sh"; visible: root.msiEc }
        Mode { icon: "󰜍"; label: I18n.t("dash.mode.turbo"); value: Sys.turbo; script: "turbo_toggle.sh" }
        Mode { icon: "󰌬"; label: I18n.t("dash.mode.kbd"); value: Sys.kbdProfile; script: "kbd_cycle.sh" }
        Mode { icon: "󰌌"; label: I18n.t("dash.mode.layout"); value: Sys.kbLayout; script: "kb_layout.sh cycle" }
    }

    Card {
        spacing: 8
        Info { label: I18n.t("dash.machine.cpu"); value: Sys.cpuModel }
        Info { label: I18n.t("dash.machine.ram"); value: Sys.memInfo }
        Info { label: I18n.t("dash.machine.kernel"); value: Sys.kernel }
        Info { label: I18n.t("dash.machine.network"); value: "↓ " + root.fmtRate(Sys.netDown) + "   ↑ " + root.fmtRate(Sys.netUp) }
    }
}
