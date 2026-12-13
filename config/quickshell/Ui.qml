// ============================================================
//  NEO — Ui.qml · stato dell'interfaccia (popup) + IPC + token.
// ============================================================
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: root

    // ---- tipografia ----
    // Inter per tutto il testo (cifre tabellari dove il valore cambia),
    // Nerd Font per i glifi icona e i dati tecnici.
    readonly property string sans: "Inter"
    readonly property string mono: "JetBrainsMono Nerd Font"
    readonly property var tabular: ({ "tnum": 1 })

    // ---- raggi ----
    readonly property int rControl: 12
    readonly property int rCard: 18
    readonly property int rPanel: 26

    // ---- spazi ----
    readonly property int padPanel: 16
    readonly property int gap: 8

    // ---- motion ----
    readonly property int durFast: 140
    readonly property int durMove: 260

    // ---- superfici: toni sovrapposti al posto dei bordi ----
    readonly property color fill: glass(Theme.on_surface, 0.06)
    readonly property color fillHover: glass(Theme.on_surface, 0.11)
    readonly property color hairline: glass(Theme.on_surface, 0.09)

    // ---- modalità vetrina: dati neutri per screenshot pubblici ----
    readonly property bool preview: {
        var p = Quickshell.env("NEO_PREVIEW");
        return p !== null && p !== undefined && String(p) === "1";
    }

    // ---- pannelli: uno solo aperto alla volta ("" = nessuno) ----
    property string openPanel: ""
    property int dashTab: 0
    readonly property bool dashOpen: openPanel === "dash"
    readonly property bool wifiOpen: openPanel === "wifi"
    readonly property bool btOpen: openPanel === "bt"
    readonly property bool powerOpen: openPanel === "power"
    readonly property bool calOpen: openPanel === "cal"

    // dove aprire il pannello: centro del pulsante (-1 = bordo destro) e schermo
    property real anchorX: -1
    property var panelScreen: null
    // pannello a cui tornare, se si arriva dal control center
    property string returnTo: ""
    // i cambi fatti dalla shell non mostrano l'OSD
    property double osdQuietUntil: 0

    // finestre della barra: restano cliccabili mentre un pannello ha il grab
    property var barWindows: []

    // ---- tooltip hover, ancorato all'elemento ----
    property string tip: ""
    property bool tipVisible: false
    property real tipX: 0
    property var tipScreen: null

    function showTip(item, text) {
        if (text === "") return;
        var w = item.QsWindow.window;
        root.tipScreen = w ? w.screen : null;
        root.tipX = item.mapToItem(null, item.width / 2, 0).x;
        root.tip = text;
        root.tipVisible = true;
    }
    function hideTip() { root.tipVisible = false; }

    // ---- helper: colore semitrasparente ----
    function glass(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    // ---- helper: esegui un comando esterno (detached via Hyprland) ----
    // Hyprland >= 0.55 usa il dispatcher Lua: il vecchio `exec <cmd>` non è più valido.
    function exec(cmd) {
        Hyprland.dispatch('hl.dsp.exec_cmd("' + String(cmd).replace(/"/g, '\\"') + '")');
    }

    function focusedScreen() {
        var m = Hyprland.focusedMonitor;
        return Quickshell.screens.find(s => m && s.name === m.name) ?? Quickshell.screens[0];
    }
    // `item` è il pulsante della barra; senza, si apre sullo schermo attivo
    function open(name, item) {
        var w = item ? item.QsWindow.window : null;
        root.hideTip();
        root.returnTo = "";
        root.anchorX = item ? item.mapToItem(null, item.width / 2, 0).x : -1;
        root.panelScreen = w ? w.screen : root.focusedScreen();
        root.openPanel = name;
    }
    function togglePanel(name, item) {
        if (root.openPanel === name) root.closeAll();
        else root.open(name, item);
    }
    function toggleDash() { root.togglePanel("dash"); }
    function toggleWifi(item) { root.togglePanel("wifi", item); }
    function toggleBt(item) { root.togglePanel("bt", item); }
    function togglePower() { root.togglePanel("power"); }
    function toggleCal() { root.togglePanel("cal"); }
    function openDashTab(t) {
        root.dashTab = t;
        root.open("dash");
    }
    // dal control center: stessa posizione e freccia per tornare
    function drill(name) {
        root.returnTo = root.openPanel;
        root.openPanel = name;
    }
    function goBack() {
        var to = root.returnTo;
        root.returnTo = "";
        root.openPanel = to;
    }
    function quietOsd() { root.osdQuietUntil = Date.now() + 600; }
    function closeAll() { root.openPanel = ""; root.returnTo = ""; }
    // diretto: loginctl lock-session richiede un lock_cmd in hypridle.conf
    function lock() { root.exec("pidof hyprlock || hyprlock"); }
    function logout() { Hyprland.dispatch("hl.dsp.exit()"); }

    // ---- IPC: richiamabile con `quickshell ipc call cc <funzione>` ----
    IpcHandler {
        target: "cc"
        function toggle(): void { root.toggleDash(); }
        function toggleWifi(): void { root.toggleWifi(); }
        function toggleBluetooth(): void { root.toggleBt(); }
        function togglePower(): void { root.togglePower(); }
        function toggleCal(): void { root.toggleCal(); }
        function tab(t: int): void { root.openDashTab(Math.max(0, Math.min(3, t))); }
        function close(): void { root.closeAll(); }
        function tip(t: string): void { root.tip = t; root.tipX = 960; root.tipVisible = t !== ""; }
    }
}
