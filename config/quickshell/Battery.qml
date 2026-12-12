// ============================================================
//  NEO — Battery.qml · stato della batteria, condiviso da barra e pannello.
// ============================================================
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    id: root
    readonly property var dev: UPower.displayDevice
    readonly property bool present: dev !== null && dev.isPresent
    readonly property int state: dev ? dev.state : UPowerDeviceState.Unknown
    readonly property int pct: dev ? Math.round(dev.percentage * 100) : 0
    readonly property bool charging: state === UPowerDeviceState.Charging
    readonly property bool full: state === UPowerDeviceState.FullyCharged
    readonly property bool low: present && pct <= 20 && !charging && !full

    readonly property string icon: {
        if (charging) return "󰂅";
        if (full) return "󰁹";
        if (pct >= 75) return "󰂂";
        if (pct >= 50) return "󰁿";
        if (pct >= 25) return "󰁽";
        return "󰁻";
    }
    readonly property string status: {
        if (charging) return I18n.t("battery.charging");
        if (full) return I18n.t("battery.full");
        if (state === UPowerDeviceState.Discharging) return I18n.t("battery.discharging");
        if (state === UPowerDeviceState.Empty) return I18n.t("battery.empty");
        if (state === UPowerDeviceState.PendingCharge || state === UPowerDeviceState.PendingDischarge) return I18n.t("battery.pending");
        return I18n.t("battery.battery");
    }
    readonly property string time: {
        if (!dev) return "";
        var t = charging ? dev.timeToFull : dev.timeToEmpty;
        if (!isFinite(t) || t <= 0) return "";
        var h = Math.floor(t / 3600);
        var m = Math.floor((t % 3600) / 60);
        return I18n.t(charging ? "battery.timeToFull" : "battery.timeLeft", (h > 0 ? h + "h " : "") + m + "m");
    }

    // la batteria fisica: salute e potenza non ci sono sul displayDevice
    readonly property var cell: {
        var devs = UPower.devices.values;
        for (var i = 0; i < devs.length; i++)
            if (devs[i] && devs[i].isLaptopBattery) return devs[i];
        return dev;
    }
    readonly property string health: cell && cell.healthSupported ? Math.round(cell.healthPercentage) + "%" : "—"
    readonly property string power: {
        if (!cell || !isFinite(cell.changeRate)) return "—";
        var v = Math.abs(cell.changeRate);
        return (v < 0.1 ? 0 : Math.round(v * 10) / 10) + " W";
    }
}
