// ============================================================
//  NEO — BluetoothPanel.qml · pannello Bluetooth.
//  Tastiera: frecce per scegliere, Invio per connettere.
// ============================================================
import QtQuick
import Quickshell
import Quickshell.Bluetooth

Panel {
    id: win
    name: "bt"

    property int cursor: -1
    property var pairingDev: null   // da connettere appena associato

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool on: adapter !== null && adapter.enabled
    // connessi in cima, poi gli associati, poi il resto; in fondo chi non ha nome
    readonly property var devices: {
        if (!on) return [];
        var rank = d => d.connected ? 0 : (d.paired ? 1 : (d.deviceName !== "" ? 2 : 3));
        return [...adapter.devices.values].sort((a, b) => rank(a) - rank(b) || a.name.localeCompare(b.name));
    }

    function clickDevice(dev) {
        if (!dev) return;
        if (dev.pairing) dev.cancelPair();
        else if (dev.connected) dev.disconnect();
        else if (dev.paired) dev.connect();
        else { win.pairingDev = dev; dev.pair(); }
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
        if (i.indexOf("gaming") >= 0) return "󰊗";
        if (i.indexOf("phone") >= 0) return "󰄜";
        return "󰂯";
    }
    function isBusy(dev) {
        return dev.pairing || dev.state === BluetoothDeviceState.Connecting
            || dev.state === BluetoothDeviceState.Disconnecting;
    }
    function statusOf(dev) {
        if (dev.pairing) return I18n.t("bt.pairing");
        if (dev.state === BluetoothDeviceState.Connecting) return I18n.t("common.connecting");
        if (dev.connected) return I18n.t("common.connected");
        return dev.paired ? I18n.t("bt.paired") : "";
    }

    Connections {
        target: win.pairingDev
        function onPairedChanged() {
            var dev = win.pairingDev;
            if (!dev || !dev.paired) return;
            win.pairingDev = null;
            dev.trusted = true;
            dev.connect();
        }
    }

    onVisibleChanged: {
        cursor = -1;
        // la ricerca consuma e disturba l'audio: non resta accesa a pannello chiuso
        if (!visible && win.on && win.adapter.discovering) win.adapter.discovering = false;
    }
    onKeyPressed: (e) => {
        var n = win.devices.length;
        if (e.key === Qt.Key_Down && n > 0) win.cursor = Math.min(n - 1, win.cursor + 1);
        else if (e.key === Qt.Key_Up && n > 0) win.cursor = Math.max(0, win.cursor - 1);
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.clickDevice(win.devices[win.cursor]);
        else return;
        list.positionViewAtIndex(win.cursor, ListView.Contain);
        e.accepted = true;
    }

    PanelHeader {
        title: I18n.t("bt.title")
        subtitle: !win.on ? I18n.t("bt.off")
                : win.adapter.discovering ? I18n.t("bt.scanning") : ""
        busy: win.on && win.adapter.discovering
        switchChecked: win.on
        onSearchClicked: win.adapter.discovering = !win.adapter.discovering
        onSwitched: (next) => { if (win.adapter) win.adapter.enabled = next; }
    }

    ListView {
        id: list
        width: parent.width
        height: Math.min(contentHeight, 370)
        visible: count > 0
        model: ScriptModel { values: win.devices }
        spacing: 2
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        delegate: DeviceRow {
            required property var modelData
            required property int index
            icon: win.devIcon(modelData)
            title: modelData.name !== "" ? modelData.name : modelData.address
            subtitle: win.statusOf(modelData)
            action: I18n.t(modelData.connected ? "common.disconnect" : (modelData.paired ? "common.connect" : "bt.pair"))
            // battery è 0..1
            trailing: modelData.batteryAvailable ? Math.round(modelData.battery * 100) + "%" : ""
            connected: modelData.connected
            busy: win.isBusy(modelData)
            current: win.cursor === index
            removable: modelData.paired
            onClicked: win.clickDevice(modelData)
            onRemoved: win.forgetDevice(modelData)
        }
    }

    EmptyState {
        visible: win.devices.length === 0
        icon: win.on ? "󰂯" : "󰂲"
        text: !win.on ? I18n.t("bt.off") : (win.adapter.discovering ? I18n.t("bt.scanning") : I18n.t("bt.none"))
    }
}
