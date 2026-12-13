// ============================================================
//  NEO — WifiPanel.qml · pannello Wi-Fi.
//  Tastiera: frecce per scegliere, Invio per connettere.
// ============================================================
import QtQuick
import Quickshell
import Quickshell.Networking

Panel {
    id: win
    name: "wifi"

    property var wifiDev: null
    property var trackedNet: null   // rete di cui seguiamo esito/errori
    property var targetNet: null    // rete in attesa di password

    property bool promptVisible: false
    property string promptSsid: ""
    property string promptPass: ""
    property string errorMsg: ""
    property int focusTries: 0
    property int cursor: -1
    property bool showPass: false

    // ---- selezione del device Wi-Fi ----
    // NB: Networking.devices è un ObjectModel, non un array JS:
    // si usa .values (devices.length / devices[i] sono undefined!).
    function findWifi() {
        var vals = Networking.devices.values;
        for (var i = 0; i < vals.length; i++) {
            if (vals[i].type === DeviceType.Wifi) {
                if (win.wifiDev !== vals[i]) win.wifiDev = vals[i];
                return;
            }
        }
        if (win.wifiDev !== null) win.wifiDev = null;
    }

    // ---- stato / sicurezza ----
    function isOpen(sec) {
        return sec === WifiSecurityType.Open || sec === WifiSecurityType.Owe;
    }
    function isPsk(sec) {
        return sec === WifiSecurityType.WpaPsk
            || sec === WifiSecurityType.Wpa2Psk
            || sec === WifiSecurityType.Sae;
    }
    function currentSsid() {
        if (!win.wifiDev) return "";
        var vals = win.wifiDev.networks.values;
        for (var i = 0; i < vals.length; i++) {
            if (vals[i].connected) return vals[i].name;
        }
        return "";
    }
    function connectingSsid() {
        if (!win.wifiDev) return "";
        var vals = win.wifiDev.networks.values;
        for (var i = 0; i < vals.length; i++) {
            if (vals[i].state === ConnectionState.Connecting) return vals[i].name;
        }
        return "";
    }
    function ssidFor(index, name) {
        if (!Ui.preview) return name;
        var demo = I18n.lang === "it"
                 ? ["Home", "Home 5G", "Studio", "Casa al mare", "Ospiti"]
                 : ["Home", "Home 5G", "Studio", "Beach house", "Guest"];
        return demo[index % demo.length];
    }
    function failText(reason) {
        if (reason === ConnectionFailReason.NoSecrets) return I18n.t("wifi.error.noSecrets");
        if (reason === ConnectionFailReason.WifiAuthTimeout) return I18n.t("wifi.error.authTimeout");
        if (reason === ConnectionFailReason.WifiNetworkLost) return I18n.t("wifi.error.networkLost");
        if (reason === ConnectionFailReason.WifiClientFailed) return I18n.t("wifi.error.clientFailed");
        if (reason === ConnectionFailReason.WifiClientDisconnected) return I18n.t("wifi.error.disconnected");
        return I18n.t("wifi.error.generic");
    }

    // ---- lista reti: connessa in cima, poi le note, poi per segnale ----
    property var netList: {
        var dev = win.wifiDev;
        if (!dev || !Networking.wifiEnabled) return [];

        // .values è reattivo: la lista si aggiorna da sola quando cambia lo scan.
        var vals = dev.networks.values;
        var rows = [];
        for (var i = 0; i < vals.length; i++) {
            var n = vals[i];
            if (!n || n.name === "") continue;
            rows.push({ net: n, connected: n.connected, known: n.known, name: n.name,
                        // a fasce: il segnale oscilla e le righe ballerebbero
                        bars: Math.round(n.signalStrength * 4) });
        }
        rows.sort(function(a, b) {
            if (a.connected !== b.connected) return a.connected ? -1 : 1;
            if (a.known !== b.known) return a.known ? -1 : 1;
            if (a.bars !== b.bars) return b.bars - a.bars;
            return a.name.localeCompare(b.name);
        });

        var out = [];
        for (var j = 0; j < rows.length; j++) out.push(rows[j].net);
        return out;
    }

    // ---- scansione: attiva solo a pannello aperto (risparmia batteria) ----
    function syncScanner() {
        if (!win.wifiDev) return;
        var enable = win.visible && Networking.wifiEnabled && Networking.wifiHardwareEnabled;
        if (win.wifiDev.scannerEnabled !== enable) win.wifiDev.scannerEnabled = enable;
    }
    function refreshScan() {
        win.findWifi();
        if (!win.wifiDev) return;
        win.errorMsg = "";
        win.wifiDev.scannerEnabled = false;
        Qt.callLater(function() { win.syncScanner(); });
    }

    // ---- interazione rete ----
    function clickNetwork(net) {
        if (!net) return;
        win.errorMsg = "";
        win.trackedNet = net;

        if (net.state === ConnectionState.Connecting || net.state === ConnectionState.Disconnecting) return;

        if (net.connected) {
            win.cancelPrompt();
            net.disconnect();
            return;
        }
        if (net.known) {
            win.cancelPrompt();
            net.connect();          // riusa il profilo salvato in NetworkManager
            return;
        }
        if (win.isOpen(net.security)) {
            win.cancelPrompt();
            net.connect();          // rete aperta: nessuna password
            return;
        }
        if (win.isPsk(net.security)) {
            win.targetNet = net;
            win.promptSsid = net.name;
            passInput.text = "";
            win.promptVisible = true;
            win.requestPromptFocus();
            return;
        }
        win.errorMsg = I18n.t("wifi.error.unsupported");
    }
    function submitPrompt() {
        var net = win.targetNet;
        if (!net) { win.cancelPrompt(); return; }
        if (win.promptPass === "") { win.errorMsg = I18n.t("wifi.error.emptyPassword"); return; }

        win.trackedNet = net;
        win.promptVisible = false;
        win.targetNet = null;
        win.errorMsg = "";
        net.connectWithPsk(win.promptPass);
        win.showPass = false;
        passInput.text = "";
        win.refocus();
    }
    function cancelPrompt() {
        win.promptVisible = false;
        win.targetNet = null;
        win.showPass = false;
        passInput.text = "";
        win.refocus();
    }
    function forgetNetwork(net) {
        win.trackedNet = null;
        if (net.connected) net.disconnect();
        net.forget();
    }
    onKeyPressed: (e) => {
        var n = win.netList.length;
        if (e.key === Qt.Key_Down && n > 0) win.cursor = Math.min(n - 1, win.cursor + 1);
        else if (e.key === Qt.Key_Up && n > 0) win.cursor = Math.max(0, win.cursor - 1);
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.clickNetwork(win.netList[win.cursor]);
        else return;
        list.positionViewAtIndex(win.cursor, ListView.Contain);
        e.accepted = true;
    }
    function requestPromptFocus() {
        win.focusTries = 0;
        focusTimer.restart();
    }

    Component.onCompleted: win.findWifi()

    onVisibleChanged: {
        win.cursor = -1;
        if (win.visible) {
            win.errorMsg = "";
            win.findWifi();
        } else {
            win.cancelPrompt();
            win.trackedNet = null;
            win.errorMsg = "";
        }
        win.syncScanner();
    }
    onWifiDevChanged: win.syncScanner()

    // Il device (o la lista) può comparire dopo l'avvio di NetworkManager.
    Connections {
        target: Networking.devices
        function onValuesChanged() { win.findWifi(); }
    }
    Connections {
        target: Networking
        function onWifiEnabledChanged() { win.syncScanner(); }
        function onWifiHardwareEnabledChanged() { win.syncScanner(); }
    }
    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: if (win.wifiDev === null) win.findWifi()
    }

    // Esiti della connessione tentata (password errata, timeout, ...).
    Connections {
        target: win.trackedNet
        function onConnectionFailed(reason) {
            win.errorMsg = win.failText(reason);
            var net = win.trackedNet;
            // Profilo salvato ma senza secret validi: riapri il prompt.
            if (reason === ConnectionFailReason.NoSecrets && net && !net.connected
                    && win.isPsk(net.security) && !win.promptVisible) {
                win.targetNet = net;
                win.promptSsid = net.name;
                passInput.text = "";
                win.promptVisible = true;
                win.requestPromptFocus();
            }
        }
        function onConnectedChanged() {
            if (win.trackedNet && win.trackedNet.connected) win.errorMsg = "";
        }
    }

    // Il focus sulla layer-shell arriva in modo asincrono: riprova qualche volta.
    Timer {
        id: focusTimer
        interval: 120
        repeat: false
        onTriggered: {
            if (!win.promptVisible) return;
            passInput.forceActiveFocus();
            if (!passInput.activeFocus && win.focusTries < 12) {
                win.focusTries++;
                focusTimer.restart();
            }
        }
    }

    readonly property string statusText: {
        if (!Networking.wifiEnabled) return I18n.t("wifi.off");
        if (!Networking.wifiHardwareEnabled) return I18n.t("wifi.rfkill");
        if (connectingSsid() !== "") return I18n.t("wifi.connecting", Ui.preview ? "Home" : connectingSsid());
        if (currentSsid() !== "") return I18n.t("wifi.connected", Ui.preview ? "Home" : currentSsid());
        return "";
    }

    PanelHeader {
        title: I18n.t("wifi.title")
        subtitle: win.statusText
        subtitleColor: Networking.wifiEnabled && !Networking.wifiHardwareEnabled
                       ? Theme.warning : Theme.on_surface_variant
        switchChecked: Networking.wifiEnabled
        onSearchClicked: win.refreshScan()
        onSwitched: (next) => Networking.wifiEnabled = next
    }

    // ---- prompt password: sopra la lista, vicino al titolo ----
    Card {
        visible: win.promptVisible
        spacing: 10

        Label {
            width: parent.width
            text: I18n.t("wifi.passwordFor", Ui.preview ? "Home" : win.promptSsid)
            font.weight: 500
        }
        Row {
            width: parent.width
            spacing: 8
            Rectangle {
                width: parent.width - 48
                height: 40
                radius: 20
                color: Theme.background
                border.color: passInput.activeFocus ? Theme.accent : Ui.hairline
                border.width: 1

                TextInput {
                    id: passInput
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 40
                    verticalAlignment: TextInput.AlignVCenter
                    font.family: Ui.sans
                    font.pixelSize: 13
                    color: Theme.on_surface
                    selectionColor: Theme.accent_dim
                    echoMode: win.showPass ? TextInput.Normal : TextInput.Password
                    selectByMouse: true
                    clip: true
                    onTextChanged: win.promptPass = text
                    onAccepted: win.submitPrompt()
                    Keys.onEscapePressed: win.cancelPrompt()
                }
                Label {
                    x: 16
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("wifi.password")
                    dim: true
                    visible: passInput.text === ""
                }
                IconBtn {
                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    width: 32
                    height: 32
                    filled: false
                    icon: win.showPass ? "󰈉" : "󰈈"
                    onClicked: win.showPass = !win.showPass
                }
            }
            IconBtn {
                width: 40
                height: 40
                primary: true
                icon: "󰁔"
                enabled: win.promptPass !== ""
                onClicked: win.submitPrompt()
            }
        }
        Label {
            text: I18n.t("wifi.hint")
            font.pixelSize: 11
            dim: true
        }
    }

    Label {
        x: 4
        width: parent.width - 8
        visible: win.errorMsg !== ""
        text: win.errorMsg
        font.pixelSize: 12
        color: Theme.danger
        wrapMode: Text.WordWrap
    }

    ListView {
        id: list
        width: parent.width
        height: Math.min(contentHeight, 370)
        visible: count > 0
        model: ScriptModel { values: win.netList }
        spacing: 2
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        delegate: DeviceRow {
            required property var modelData
            required property int index
            icon: Wifi.sigIcon(modelData.signalStrength * 100)
            title: win.ssidFor(index, modelData.name)
            subtitle: modelData.connected ? I18n.t("common.connected")
                    : (modelData.known ? I18n.t("wifi.saved") : "")
            action: I18n.t(modelData.connected ? "common.disconnect" : "common.connect")
            trailing: win.isOpen(modelData.security) ? "" : "󰌾"
            trailingIcon: true
            connected: modelData.connected
            busy: modelData.state === ConnectionState.Connecting
                  || modelData.state === ConnectionState.Disconnecting
            current: win.cursor === index
            removable: modelData.known
            onClicked: win.clickNetwork(modelData)
            onRemoved: win.forgetNetwork(modelData)
        }
    }

    EmptyState {
        visible: win.netList.length === 0
        icon: Networking.wifiEnabled ? "󰤯" : "󰤮"
        text: Networking.wifiEnabled ? I18n.t("wifi.searching") : I18n.t("wifi.off")
    }
}
