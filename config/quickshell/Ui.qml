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

    function togglePanel(name) {
        root.hideTip();
        root.openPanel = root.openPanel === name ? "" : name;
    }
    function toggleDash() { root.togglePanel("dash"); }
    function toggleWifi() { root.togglePanel("wifi"); }
    function toggleBt() { root.togglePanel("bt"); }
    function togglePower() { root.togglePanel("power"); }
    function toggleCal() { root.togglePanel("cal"); }
    function openDashTab(t) {
        root.hideTip();
        root.dashTab = t;
        root.openPanel = "dash";
    }
    function closeAll() { root.openPanel = ""; }
    function logout() { Hyprland.dispatch("hl.dsp.exit()"); }

    // ---- IPC: richiamabile con `quickshell ipc call cc <funzione>` ----
    IpcHandler {
        target: "cc"
        function toggle(): void { root.toggleDash(); }
        function toggleWifi(): void { root.toggleWifi(); }
        function toggleBluetooth(): void { root.toggleBt(); }
        function togglePower(): void { root.togglePower(); }
        function toggleCal(): void { root.toggleCal(); }
        function tab(t: int): void { root.openDashTab(t); }
        function close(): void { root.closeAll(); }
        function tip(t: string): void { root.tip = t; root.tipX = 960; root.tipVisible = t !== ""; }
    }
}
