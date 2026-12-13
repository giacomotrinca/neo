// ============================================================
//  NEO — Sys.qml · stato di sistema (polling + streaming).
//  Singleton: un solo set di Process/Timer per l'intera shell.
// ============================================================
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string configDir: Quickshell.shellDir
    readonly property string scriptDir: configDir + "/scripts"

    // ---- orologio ----
    SystemClock { id: clock; precision: SystemClock.Minutes }
    readonly property string time: Qt.formatDateTime(clock.date, "HH:mm")
    readonly property double now: clock.date.getTime() / 1000
    readonly property string date: I18n.qtLocale.toString(clock.date, "ddd dd MMM")

    // ---- valori testo (popolati dai poller) ----
    property int    uptimeSec: 0
    property string cpu: "0"
    property string cpuTemp: "0"
    property string mem: "0"
    property string gpu: "0"
    property string gpuTemp: "0"

    property bool   nvidiaOff: true
    property string nvidiaName: "NVIDIA"
    property string nvidiaUtil: "0"
    property string nvidiaTemp: "0"
    property string nvidiaPower: "0"

    property string weatherTemp: "--"
    property string weatherDesc: ""
    property string weatherIcon: "󰖙"
    property string host: ""
    property string kernel: ""
    property string cpuModel: ""
    property string memInfo: ""
    readonly property string memUsed: memInfo.split(" / ")[0]

    property int    brightness: 0
    property string backlight: ""       // cartella sysfs; vuota = nessuno schermo regolabile
    property int    backlightMax: 1

    property bool   hasProfiles: false  // power-profiles-daemon attivo
    property string shiftMode: "…"
    property string fanMode: "…"
    property string turbo: "…"
    property string kbdProfile: "…"
    property string kbLayout: "?"

    property var    quickApps: []

    readonly property int notifCount: notifications.length
    property int    seenId: -1          // ultima notifica vista (-1 = non ancora letto)
    readonly property int unread: seenId < 0 ? 0 : notifications.filter(n => n.id > seenId).length
    property bool   dnd: false
    property var    notifications: []

    property var cava: []

    // ---- rete & caffeine ----
    property int    netDown: 0
    property int    netUp: 0
    property bool   caffeine: false

    // ---- chi sta guardando: i dati si leggono solo se visibili ----
    readonly property bool watchDash: Ui.dashOpen
    readonly property bool watchSystem: Ui.dashOpen && Ui.dashTab === 2
    readonly property bool watchMedia: Ui.dashOpen && Ui.dashTab === 1
    readonly property bool watchNotif: Ui.dashOpen && Ui.dashTab === 3
    onWatchNotifChanged: markSeen()

    function parse(text, fallback) {
        try { return JSON.parse(text); }
        catch (e) { return fallback; }
    }

    // ---- comandi: aggiornano subito lo stato, la lettura poi conferma ----
    // minimo 1%: a zero lo schermo si spegne del tutto
    function setBrightness(v) {
        Ui.quietOsd();
        root.brightness = Math.max(1, Math.min(100, Math.round(v)));
        brightnessTimer.start();
    }
    // trascinando il cursore parte al massimo un comando ogni 40 ms
    Timer { id: brightnessTimer; interval: 40; onTriggered: Ui.exec("brightnessctl -q set " + root.brightness + "%") }
    function setDnd(next) {
        root.dnd = next;
        Ui.exec("dunstctl set-paused " + (next ? "true" : "false"));
    }
    function toggleCaffeine() {
        root.caffeine = !root.caffeine;
        Ui.exec(root.scriptDir + "/caffeine.sh toggle");
    }
    function clearNotifications() {
        root.notifications = [];
        Ui.exec("dunstctl history-clear");
    }
    function dismissNotification(id) {
        root.notifications = root.notifications.filter(n => n.id !== id);
        Ui.exec("dunstctl history-rm " + id);
    }
    function markSeen() {
        root.seenId = root.notifications.reduce((m, n) => Math.max(m, n.id), 0);
    }
    function toggleNvidiaMonitor() {
        Ui.exec(root.scriptDir + "/nvidia_mon.sh");
        modesTimer.restart();
    }

    // dopo un cambio di profilo: rilegge appena lo script ha finito
    function refreshModes() { modesTimer.restart(); }
    Timer {
        id: modesTimer
        interval: 400
        onTriggered: { pollNvidia.running = true; pollShift.running = true; pollFan.running = true; pollTurbo.running = true; pollKbd.running = true; pollKbLayout.running = true; }
    }

    // ---- poller one-shot ----
    Component.onCompleted: {
        pollSysinfo.running = true;
        pollUptime.running = true;
        pollProfiles.running = true;
        pollBacklight.running = true;
        pollQuickApps.running = true;
        pollDnd.running = true;
        pollCaffeine.running = true;
    }

    Process { id: pollUptime; command: ["sh", "-c", root.scriptDir + "/uptime.sh"]; stdout: StdioCollector { onStreamFinished: root.uptimeSec = parseInt(this.text.trim()) || 0 } }
    Process { id: pollCpu;    command: ["sh", "-c", root.scriptDir + "/cpu.sh"];     stdout: StdioCollector { onStreamFinished: root.cpu = this.text.trim() } }
    Process { id: pollMem;    command: ["sh", "-c", root.scriptDir + "/mem.sh"];     stdout: StdioCollector { onStreamFinished: root.mem = this.text.trim() } }
    Process { id: pollGpu;    command: ["sh", "-c", root.scriptDir + "/gpu_usage.sh"]; stdout: StdioCollector { onStreamFinished: root.gpu = this.text.trim() } }

    Process {
        id: pollNvidia
        command: ["sh", "-c", root.scriptDir + "/nvidia.sh"]
        stdout: StdioCollector {
            onStreamFinished: {
                var o = root.parse(this.text, null);
                if (!o) return;
                root.nvidiaOff = o.off;
                root.nvidiaName = o.name;
                root.nvidiaUtil = o.util;
                root.nvidiaTemp = o.temp;
                root.nvidiaPower = o.power;
            }
        }
    }

    Process {
        id: pollWeather
        command: ["sh", "-c", root.scriptDir + "/weather.sh"]
        stdout: StdioCollector {
            onStreamFinished: {
                var o = root.parse(this.text, null);
                if (!o) return;
                root.weatherTemp = o.temp;
                root.weatherDesc = o.desc;
                root.weatherIcon = o.icon;
            }
        }
    }

    Process {
        id: pollSysinfo
        command: ["sh", "-c", root.scriptDir + "/sysinfo.sh"]
        stdout: StdioCollector {
            onStreamFinished: {
                var o = root.parse(this.text, null);
                if (!o) return;
                root.host = o.host;
                root.kernel = o.kernel;
                root.cpuModel = o.cpu;
                root.memInfo = o.mem.replace("/", " / ").replace(/Gi/g, " GiB").replace(/Mi/g, " MiB");
            }
        }
    }

    Process {
        id: pollBacklight
        command: ["sh", "-c", "for d in /sys/class/backlight/*; do [ -r $d/brightness ] && echo $d $(cat $d/max_brightness) && break; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                var p = this.text.trim().split(" ");
                if (p.length < 2) return;
                root.backlightMax = parseInt(p[1]) || 1;
                root.backlight = p[0];
            }
        }
    }
    // il kernel notifica le scritture: i tasti luminosità si vedono subito
    FileView {
        id: backlightFile
        path: root.backlight !== "" ? root.backlight + "/brightness" : ""
        watchChanges: true
        onFileChanged: reload()
        onLoaded: if (!brightnessTimer.running) root.brightness = Math.round(parseInt(text()) * 100 / root.backlightMax) || 0
    }
    Process { id: pollProfiles; command: ["sh", "-c", root.scriptDir + "/cpu_profile.sh"]; stdout: StdioCollector { onStreamFinished: root.hasProfiles = this.text.trim() !== "unknown" } }
    Process { id: pollShift;      command: ["sh", "-c", root.scriptDir + "/shift_mode.sh"];  stdout: StdioCollector { onStreamFinished: root.shiftMode = this.text.trim() } }
    Process { id: pollFan;        command: ["sh", "-c", root.scriptDir + "/fan_mode.sh"];    stdout: StdioCollector { onStreamFinished: root.fanMode = this.text.trim() } }
    Process { id: pollTurbo;      command: ["sh", "-c", root.scriptDir + "/turbo.sh"];       stdout: StdioCollector { onStreamFinished: root.turbo = this.text.trim() } }
    Process { id: pollKbd;        command: ["sh", "-c", root.scriptDir + "/kbd_profile.sh"]; stdout: StdioCollector { onStreamFinished: root.kbdProfile = this.text.trim() } }

    Process {
        id: pollNotif
        command: ["sh", "-c", root.scriptDir + "/notifications.sh"]
        stdout: StdioCollector {
            onStreamFinished: {
                var arr = root.parse(this.text, []);
                root.notifications = arr;
                // prima lettura, scheda aperta o dunst riavviato (gli id ripartono)
                var top = arr.reduce((m, n) => Math.max(m, n.id), 0);
                if (root.seenId < 0 || root.watchNotif || (arr.length > 0 && top < root.seenId)) root.markSeen();
            }
        }
    }

    Process { id: pollDnd; command: ["sh", "-c", "dunstctl is-paused"]; stdout: StdioCollector { onStreamFinished: root.dnd = (this.text.trim() === "true") } }

    Process { id: pollNet; command: ["sh", "-c", root.scriptDir + "/net.sh"]; stdout: StdioCollector { onStreamFinished: { var o = root.parse(this.text, null); if (!o) return; root.netDown = o.down; root.netUp = o.up; } } }
    Process { id: pollCaffeine; command: ["sh", "-c", root.scriptDir + "/caffeine.sh status"]; stdout: StdioCollector { onStreamFinished: root.caffeine = (this.text.trim() === "on") } }
    Process { id: pollKbLayout; command: ["sh", "-c", root.scriptDir + "/kb_layout.sh status"]; stdout: StdioCollector { onStreamFinished: root.kbLayout = this.text.trim() } }

    Process {
        id: pollQuickApps
        command: ["sh", "-c", "cat " + root.configDir + "/quickapps.json"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.quickApps = root.parse(this.text, []);
            }
        }
    }

    Process { id: pollCpuTemp; command: ["sh", "-c", root.scriptDir + "/cpu_temp.sh"]; stdout: StdioCollector { onStreamFinished: root.cpuTemp = this.text.trim() } }
    Process { id: pollGpuTemp; command: ["sh", "-c", root.scriptDir + "/gpu_temp.sh"]; stdout: StdioCollector { onStreamFinished: root.gpuTemp = this.text.trim() } }

    // ---- timer: scheda Sistema ----
    Timer {
        interval: 3000; repeat: true; triggeredOnStart: true; running: root.watchSystem
        onTriggered: { pollCpu.running = true; pollCpuTemp.running = true; pollGpu.running = true; pollGpuTemp.running = true; pollNet.running = true; }
    }
    Timer {
        interval: 5000; repeat: true; triggeredOnStart: true; running: root.watchSystem
        onTriggered: { pollMem.running = true; pollSysinfo.running = true; pollNvidia.running = true; pollShift.running = true; pollFan.running = true; pollTurbo.running = true; pollKbd.running = true; pollKbLayout.running = true; }
    }
    // ---- timer: control center ----
    Timer { interval: 30000; repeat: true; triggeredOnStart: true; running: root.watchDash; onTriggered: { pollUptime.running = true; pollSysinfo.running = true; } }
    Timer { interval: 5000;  repeat: true; triggeredOnStart: true; running: root.watchDash; onTriggered: pollCaffeine.running = true }
    Timer { interval: 60000; repeat: true; triggeredOnStart: true; running: root.watchDash; onTriggered: pollQuickApps.running = true }
    // ---- timer: sempre attivi, lenti ----
    Timer { interval: 600000; repeat: true; triggeredOnStart: true; running: true; onTriggered: pollWeather.running = true }
    Timer { interval: 30000; repeat: true; triggeredOnStart: true; running: true; onTriggered: { pollNotif.running = true; pollDnd.running = true; pollCaffeine.running = true; } }

    // ---- notifiche: dunst segnala ogni cambio sul bus, si rilegge allora ----
    Timer { id: notifDebounce; interval: 150; onTriggered: { pollNotif.running = true; pollDnd.running = true; } }
    Process {
        command: ["setpriv", "--pdeathsig", "TERM", "gdbus", "monitor", "--session", "--dest", "org.freedesktop.Notifications", "--object-path", "/org/freedesktop/Notifications"]
        running: true
        stdout: SplitParser { onRead: notifDebounce.restart() }
    }

    // ---- cava (streaming, solo a scheda Media aperta) ----
    Process {
        id: cavaProc
        command: ["setpriv", "--pdeathsig", "TERM", "bash", root.scriptDir + "/cava.sh"]
        running: root.watchMedia
        onRunningChanged: if (!running) root.cava = []
        stdout: SplitParser {
            onRead: (data) => {
                root.cava = root.parse(data, []);
            }
        }
    }
}
