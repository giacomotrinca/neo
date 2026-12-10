// ============================================================
//  NEO — WifiPanel.qml · pannello Wi-Fi.
// ============================================================
import QtQuick
import Quickshell
import Quickshell.Networking

PanelWindow {
    id: win
    visible: Ui.wifiOpen
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    anchors.top: true
    anchors.right: true
    margins.top: 52
    margins.right: 12

    implicitWidth: 344
    implicitHeight: surface.implicitHeight

    // Serve per poter scrivere la password: keyboardFocus "OnDemand"
    // (il focus arriva solo quando si clicca il pannello, mai da solo).
    focusable: true

    property var wifiDev: null
    property var trackedNet: null   // rete di cui seguiamo esito/errori
    property var targetNet: null    // rete in attesa di password

    property bool promptVisible: false
    property string promptSsid: ""
    property string promptPass: ""
    property string errorMsg: ""
    property int focusTries: 0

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
    function sigIcon(percent) {
        if (percent >= 80) return "󰤨";
        if (percent >= 60) return "󰤥";
        if (percent >= 40) return "󰤢";
        if (percent >= 20) return "󰤟";
        return "󰤯";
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
                 ? ["Home", "Home 5G", "Studio", "Casa al mare"]
                 : ["Home", "Home 5G", "Studio", "Beach house"];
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

    // ---- lista reti: connessa in cima, poi le note, poi ordine alfabetico ----
    property var netList: {
        var dev = win.wifiDev;
        if (!dev || !Networking.wifiEnabled) return [];

        // .values è reattivo: la lista si aggiorna da sola quando cambia lo scan.
        var vals = dev.networks.values;
        var rows = [];
        for (var i = 0; i < vals.length; i++) {
            var n = vals[i];
            if (!n || n.name === "") continue;
            rows.push({ net: n, connected: n.connected, known: n.known, name: n.name });
        }
        rows.sort(function(a, b) {
            if (a.connected !== b.connected) return a.connected ? -1 : 1;
            if (a.known !== b.known) return a.known ? -1 : 1;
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
            win.promptPass = "";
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
    }
    function cancelPrompt() {
        win.promptVisible = false;
        win.targetNet = null;
        win.promptPass = "";
    }
    function requestPromptFocus() {
        win.focusTries = 0;
        focusTimer.restart();
    }

    Component.onCompleted: win.findWifi()

    onVisibleChanged: {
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
                win.promptPass = "";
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

    Surface {
        id: surface
        width: win.implicitWidth
        height: win.implicitHeight
        y: win.visible ? 0 : -6
        opacity: win.visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Ui.durPanel; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: Ui.durPanel; easing.type: Easing.OutCubic } }

        PanelHeader {
            title: I18n.t("wifi.title")
            action: I18n.t("common.search")
            switchVisible: true
            switchChecked: Networking.wifiEnabled
            onActionClicked: win.refreshScan()
            onSwitched: (next) => Networking.wifiEnabled = next
        }

        Text {
            width: parent.width
            visible: !Networking.wifiEnabled
            text: I18n.t("wifi.off")
            font.family: Ui.sans
            font.pixelSize: 12
            color: Theme.on_surface_variant
        }
        Text {
            width: parent.width
            visible: Networking.wifiEnabled && !Networking.wifiHardwareEnabled
            text: I18n.t("wifi.rfkill")
            font.family: Ui.sans
            font.pixelSize: 12
            color: Theme.warning
            wrapMode: Text.WordWrap
        }
        Text {
            width: parent.width
            visible: Networking.wifiEnabled && win.connectingSsid() !== ""
            text: I18n.t("wifi.connecting", Ui.preview ? "Home" : win.connectingSsid())
            font.family: Ui.sans
            font.pixelSize: 12
            color: Theme.on_surface_variant
            elide: Text.ElideRight
        }
        Text {
            width: parent.width
            visible: Networking.wifiEnabled && win.connectingSsid() === "" && win.currentSsid() !== ""
            text: I18n.t("wifi.connected", Ui.preview ? "Home" : win.currentSsid())
            font.family: Ui.sans
            font.pixelSize: 12
            color: Theme.on_surface_variant
            elide: Text.ElideRight
        }

        Flickable {
            width: parent.width
            height: Math.min(netCol.implicitHeight, 356)
            visible: Networking.wifiEnabled && win.netList.length > 0
            contentWidth: width
            contentHeight: netCol.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: netCol
                width: parent.width
                spacing: 2

                Repeater {
                    model: win.netList
                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        required property int index
                        property var net: modelData

                        width: netCol.width
                        height: 40
                        radius: 8
                        color: net.connected
                               ? Ui.glass(Theme.surface_bright, 0.75)
                               : (hover.containsMouse ? Ui.glass(Theme.on_surface, 0.05) : "transparent")
                        Behavior on color { ColorAnimation { duration: Ui.durFast } }
                        opacity: (net.state === ConnectionState.Connecting
                                  || net.state === ConnectionState.Disconnecting) ? 0.6 : 1

                        Tick {
                            visible: net.connected
                            vertical: true
                            anchors.left: parent.left
                            anchors.leftMargin: 2
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        MouseArea {
                            id: hover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.clickNetwork(row.net)
                        }

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 8
                            spacing: 10

                            Text {
                                width: 16
                                text: win.sigIcon(net.signalStrength * 100)
                                font.family: Ui.mono
                                font.pixelSize: 16
                                color: net.connected ? Theme.on_surface : Theme.on_surface_variant
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                width: parent.width - 114
                                text: win.ssidFor(index, net.name)
                                font.family: Ui.sans
                                font.pixelSize: 13
                                elide: Text.ElideRight
                                color: Theme.on_surface
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                width: 12
                                text: win.isOpen(net.security) ? "" : "󰌾"
                                font.family: Ui.mono
                                font.pixelSize: 12
                                color: Theme.on_surface_variant
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                width: 34
                                text: Math.round(net.signalStrength * 100) + "%"
                                font.family: Ui.mono
                                font.pixelSize: 11
                                color: Theme.on_surface_variant
                                horizontalAlignment: Text.AlignRight
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Rectangle {
                                width: 6
                                height: 6
                                radius: 3
                                anchors.verticalCenter: parent.verticalCenter
                                color: net.connected ? Theme.success
                                     : (net.state === ConnectionState.Connecting ? Theme.warning : "transparent")
                            }
                        }
                    }
                }
            }
        }

        Text {
            width: parent.width
            visible: Networking.wifiEnabled && win.wifiDev !== null && win.netList.length === 0
            text: I18n.t("wifi.none")
            font.family: Ui.sans
            font.pixelSize: 12
            color: Theme.on_surface_variant
        }

        Text {
            width: parent.width
            visible: win.errorMsg !== ""
            text: win.errorMsg
            font.family: Ui.sans
            font.pixelSize: 12
            color: Theme.accent
            wrapMode: Text.WordWrap
        }

        // ---- prompt password ----
        Rectangle {
            width: parent.width
            height: promptCol.implicitHeight + 32
            radius: Ui.rCard
            color: Theme.surface
            border.color: Ui.glass(Theme.on_surface, 0.08)
            border.width: 1
            visible: win.promptVisible

            Column {
                id: promptCol
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                Text {
                    width: parent.width
                    text: I18n.t("wifi.passwordFor", Ui.preview ? "Home" : win.promptSsid)
                    font.family: Ui.sans
                    font.pixelSize: 12
                    color: Theme.on_surface
                    elide: Text.ElideRight
                }
                Row {
                    width: parent.width
                    spacing: 8

                    Rectangle {
                        width: parent.width - 88
                        height: 32
                        radius: 8
                        color: Theme.background
                        border.color: passInput.activeFocus
                                      ? Theme.accent
                                      : Ui.glass(Theme.on_surface, 0.10)
                        border.width: 1

                        TextInput {
                            id: passInput
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            verticalAlignment: TextInput.AlignVCenter
                            font.family: Ui.sans
                            font.pixelSize: 12
                            color: Theme.on_surface
                            echoMode: TextInput.Password
                            selectByMouse: true
                            clip: true
                            focus: win.promptVisible
                            onTextChanged: win.promptPass = text
                            onAccepted: win.submitPrompt()
                            Keys.onEscapePressed: win.cancelPrompt()
                        }
                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: I18n.t("wifi.password")
                            font.family: Ui.sans
                            font.pixelSize: 12
                            color: Theme.on_surface_variant
                            visible: passInput.text === ""
                        }
                    }
                    Rectangle {
                        width: 80
                        height: 32
                        radius: 8
                        color: connectMouse.containsMouse ? Theme.accent_dim : Theme.accent
                        Behavior on color { ColorAnimation { duration: Ui.durFast } }
                        Text {
                            anchors.centerIn: parent
                            text: I18n.t("wifi.connect")
                            font.family: Ui.sans
                            font.pixelSize: 12
                            font.weight: 500
                            color: Theme.on_accent
                        }
                        MouseArea {
                            id: connectMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.submitPrompt()
                        }
                    }
                }
                Text {
                    text: I18n.t("wifi.hint")
                    font.family: Ui.sans
                    font.pixelSize: 11
                    color: Theme.on_surface_variant
                }
            }
        }
    }
}
