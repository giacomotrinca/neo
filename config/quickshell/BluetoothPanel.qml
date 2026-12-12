// ============================================================
//  NEO — BluetoothPanel.qml · pannello Bluetooth.
// ============================================================
import QtQuick
import Quickshell.Bluetooth

Panel {
    id: win
    name: "bt"

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool on: adapter !== null && adapter.enabled
    // connessi in cima, poi gli associati, poi il resto
    readonly property var devices: {
        if (!on) return [];
        var rank = d => d.connected ? 0 : (d.paired ? 1 : 2);
        return [...adapter.devices.values].sort((a, b) => rank(a) - rank(b) || a.name.localeCompare(b.name));
    }

    function clickDevice(dev) {
        if (dev.connected) dev.disconnect();
        else if (dev.paired) dev.connect();
        else { dev.pair(); dev.connect(); }
    }
    function forgetDevice(dev) {
        if (dev.connected) dev.disconnect();
        dev.forget();
    }
    function devIcon(dev) {
        var i = String(dev.icon);
        if (i.indexOf("headset") >= 0 || i.indexOf("headphone") >= 0) return "󰋋";
        if (i.indexOf("audio") >= 0) return "󰓃";
        if (i.indexOf("mouse") >= 0) return "󰍽";
        if (i.indexOf("keyboard") >= 0) return "󰌌";
        if (i.indexOf("gaming") >= 0) return "󰊴";
        if (i.indexOf("phone") >= 0) return "󰄜";
        return "󰂯";
    }

    PanelHeader {
        title: I18n.t("bt.title")
        subtitle: !win.on ? I18n.t("bt.off")
                : win.adapter.discovering ? I18n.t("bt.scanning")
                : (win.devices.length === 0 ? I18n.t("bt.none") : "")
        busy: win.on && win.adapter.discovering
        switchChecked: win.on
        onSearchClicked: win.adapter.discovering = !win.adapter.discovering
        onSwitched: (next) => { if (win.adapter) win.adapter.enabled = next; }
    }

    ListView {
        width: parent.width
        height: Math.min(contentHeight, 370)
        visible: count > 0
        model: win.devices
        spacing: 2
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        delegate: DeviceRow {
            required property var modelData
            icon: win.devIcon(modelData)
            title: modelData.name !== "" ? modelData.name : modelData.address
            subtitle: modelData.connected ? I18n.t("common.connected")
                    : (modelData.paired ? I18n.t("bt.paired") : "")
            // battery è 0..1
            trailing: modelData.batteryAvailable ? Math.round(modelData.battery * 100) + "%" : ""
            connected: modelData.connected
            onClicked: win.clickDevice(modelData)
            onRightClicked: win.forgetDevice(modelData)
        }
    }

    Label {
        x: 4
        width: parent.width - 8
        visible: win.devices.length > 0
        text: I18n.t("bt.hint")
        font.pixelSize: 11
        dim: true
    }
}
