// ============================================================
//  NEO — Wifi.qml · rete Wi-Fi corrente, condivisa da barra e pannelli.
//  NB: Networking.devices / device.networks sono ObjectModel, non
//  array JS: si usa .values.
// ============================================================
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root
    readonly property bool on: Networking.wifiEnabled
    readonly property var net: {
        var devs = Networking.devices.values;
        for (var i = 0; i < devs.length; i++) {
            if (devs[i].type !== DeviceType.Wifi) continue;
            var nets = devs[i].networks.values;
            for (var j = 0; j < nets.length; j++)
                if (nets[j].connected) return nets[j];
        }
        return null;
    }
    readonly property string ssid: Ui.preview ? "Home" : (on && net ? net.name : "")
    readonly property int signal: net ? Math.round(net.signalStrength * 100) : 0   // sorgente 0..1
    readonly property string icon: !on ? "󰤮" : sigIcon(net ? signal : 0)

    function sigIcon(percent) {
        if (percent >= 80) return "󰤨";
        if (percent >= 60) return "󰤥";
        if (percent >= 40) return "󰤢";
        if (percent >= 20) return "󰤟";
        return "󰤯";
    }
}
