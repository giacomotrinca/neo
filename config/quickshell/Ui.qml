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
    // Inter per testo e etichette, JetBrains Mono per cifre e meta,
    // Nerd Font solo per i glifi icona.
    readonly property string sans: "Inter"
    readonly property string mono: "JetBrainsMono Nerd Font"

    // ---- raggi ----
    readonly property int rControl: 8
    readonly property int rCard: 12
    readonly property int rPanel: 16

    // ---- spazi ----
    readonly property int padPanel: 16
    readonly property int gap: 8
    readonly property int rowHeight: 32

    // ---- motion: una sola curva, due durate ----
    readonly property int durFast: 140
    readonly property int durPanel: 180

    // ---- modalità vetrina: dati neutri per screenshot pubblici ----
    readonly property bool preview: {
        var p = Quickshell.env("NEO_PREVIEW");
        return p !== null && p !== undefined && String(p) === "1";
    }

    // ---- visibilità dei pannelli flottanti ----
    property bool dashOpen: false
    property bool wifiOpen: false
    property bool btOpen: false
    property bool powerOpen: false
    property int dashTab: 0
    property bool calOpen: false

    // ---- tooltip hover ----
    property string tip: ""
    property bool tipVisible: false

    // ---- ancoraggio popup alla barra ----
    property var barWindow: null
    property int popupAnchorX: 0

    // ---- helper: colore semitrasparente ----
    function glass(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    // ---- helper: esegui un comando esterno (detached via Hyprland) ----
    // Hyprland >= 0.55 usa il dispatcher Lua: il vecchio `exec <cmd>` non è più valido.
    function exec(cmd) {
        Hyprland.dispatch('hl.dsp.exec_cmd("' + String(cmd).replace(/"/g, '\\"') + '")');
    }

    function toggleDash() {
        root.dashOpen = !root.dashOpen;
        if (root.dashOpen) { root.wifiOpen = false; root.btOpen = false; root.powerOpen = false; root.calOpen = false; }
    }
    function toggleWifi() {
        root.wifiOpen = !root.wifiOpen;
        if (root.wifiOpen) { root.dashOpen = false; root.btOpen = false; root.powerOpen = false; root.calOpen = false; }
    }
    function toggleBt() {
        root.btOpen = !root.btOpen;
        if (root.btOpen) { root.dashOpen = false; root.wifiOpen = false; root.powerOpen = false; root.calOpen = false; }
    }
    function togglePower() {
        root.powerOpen = !root.powerOpen;
        if (root.powerOpen) { root.dashOpen = false; root.wifiOpen = false; root.btOpen = false; root.calOpen = false; }
    }
    function toggleCal() {
        root.calOpen = !root.calOpen;
        if (root.calOpen) { root.dashOpen = false; root.wifiOpen = false; root.btOpen = false; root.powerOpen = false; }
    }
    function logout() {
        Hyprland.dispatch("hl.dsp.exit()");
    }
    function openDashTab(t) {
        root.dashTab = t;
        root.dashOpen = true;
        root.wifiOpen = false;
        root.btOpen = false;
        root.powerOpen = false;
        root.calOpen = false;
    }
    function closeAll() {
        root.dashOpen = false;
        root.wifiOpen = false;
        root.btOpen = false;
        root.powerOpen = false;
        root.calOpen = false;
    }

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
        function tip(t: string): void { root.tip = t; root.tipVisible = t !== ""; }
    }
}
