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

    property int    brightness: 0
    property int    volume: 0
    property bool   muted: false
    property string audioKind: "speaker"

    property string cpuProfile: "…"
    property string cpuProfileTip: ""
    property string shiftMode: "…"
    property string shiftTip: ""
    property string fanMode: "…"
    property string fanTip: ""
    property bool   coolerBoost: false
    property string turbo: "…"
    property string turboTip: ""
    property string kbdProfile: "…"
    property string kbLayout: "?"

    property var    quickApps: []

    property int    notifCount: 0
    property bool   dnd: false
    property var    notifications: []

    property var cava: []

    // ---- rete & caffeine ----
    property int    netDown: 0
    property int    netUp: 0
    property bool   caffeine: false

    // ---- comandi: aggiornano subito lo stato, il poller poi conferma ----
    function setVolume(v) {
        root.volume = Math.max(0, Math.min(100, Math.round(v)));
        Ui.exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + root.volume + "%");
    }
    function toggleMute() {
        root.muted = !root.muted;
        Ui.exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ " + (root.muted ? "1" : "0"));
    }
    // minimo 1%: a zero lo schermo si spegne del tutto
    function setBrightness(v) {
        root.brightness = Math.max(1, Math.min(100, Math.round(v)));
        Ui.exec("brightnessctl -q set " + root.brightness + "%");
    }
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
        root.notifCount = 0;
        Ui.exec("dunstctl history-clear");
    }

    // dopo un cambio di profilo: rilegge appena lo script ha finito
    function refreshModes() { modesTimer.restart(); }
    Timer {
        id: modesTimer
        interval: 400
        onTriggered: { pollCpuProfile.running = true; pollShift.running = true; pollFan.running = true; pollTurbo.running = true; pollKbd.running = true; pollKbLayout.running = true; }
    }

    // ---- poller one-shot ----
    Component.onCompleted: {
        pollUptime.running = true;
        pollCpu.running = true;
        pollMem.running = true;
        pollGpu.running = true;
        pollNvidia.running = true;
        pollWeather.running = true;
        pollSysinfo.running = true;
        pollBrightness.running = true;
        pollCpuProfile.running = true;
        pollShift.running = true;
        pollFan.running = true;
        pollTurbo.running = true;
        pollKbd.running = true;
        pollNotif.running = true;
        pollDnd.running = true;
        pollNet.running = true;
        pollCaffeine.running = true;
        pollKbLayout.running = true;
        pollQuickApps.running = true;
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
                var o = JSON.parse(this.text);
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
                var o = JSON.parse(this.text);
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
                var o = JSON.parse(this.text);
                root.host = o.host;
                root.kernel = o.kernel;
                root.cpuModel = o.cpu;
                root.memInfo = o.mem;
            }
        }
    }

    Process { id: pollBrightness; command: ["sh", "-c", root.scriptDir + "/brightness.sh"]; stdout: StdioCollector { onStreamFinished: root.brightness = parseInt(this.text.trim()) || 0 } }
    Process { id: pollCpuProfile; command: ["sh", "-c", root.scriptDir + "/cpu_profile.sh"]; stdout: StdioCollector { onStreamFinished: root.cpuProfile = this.text.trim() } }
    Process { id: pollShift;      command: ["sh", "-c", root.scriptDir + "/shift_mode.sh"];  stdout: StdioCollector { onStreamFinished: root.shiftMode = this.text.trim() } }
    Process { id: pollFan;        command: ["sh", "-c", root.scriptDir + "/fan_mode.sh"];    stdout: StdioCollector { onStreamFinished: root.fanMode = this.text.trim() } }
    Process { id: pollTurbo;      command: ["sh", "-c", root.scriptDir + "/turbo.sh"];       stdout: StdioCollector { onStreamFinished: root.turbo = this.text.trim() } }
    Process { id: pollKbd;        command: ["sh", "-c", root.scriptDir + "/kbd_profile.sh"]; stdout: StdioCollector { onStreamFinished: root.kbdProfile = this.text.trim() } }

    Process {
        id: pollNotif
        command: ["sh", "-c", root.scriptDir + "/notifications.sh"]
        stdout: StdioCollector {
            onStreamFinished: {
                var arr = JSON.parse(this.text);
                root.notifications = arr;
                root.notifCount = arr.length;
            }
        }
    }

    Process { id: pollDnd; command: ["sh", "-c", "dunstctl is-paused"]; stdout: StdioCollector { onStreamFinished: root.dnd = (this.text.trim() === "true") } }

    Process { id: pollNet; command: ["sh", "-c", root.scriptDir + "/net.sh"]; stdout: StdioCollector { onStreamFinished: { var o = JSON.parse(this.text); root.netDown = o.down; root.netUp = o.up; } } }
    Process { id: pollCaffeine; command: ["sh", "-c", root.scriptDir + "/caffeine.sh status"]; stdout: StdioCollector { onStreamFinished: root.caffeine = (this.text.trim() === "on") } }
    Process { id: pollKbLayout; command: ["sh", "-c", root.scriptDir + "/kb_layout.sh status"]; stdout: StdioCollector { onStreamFinished: root.kbLayout = this.text.trim() } }

    Process {
        id: pollQuickApps
        command: ["sh", "-c", "cat " + root.configDir + "/quickapps.json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.quickApps = JSON.parse(this.text); }
                catch (e) { root.quickApps = []; }
            }
        }
    }

    // ---- timer per i poller one-shot ----
    Timer { interval: 30000; running: true; repeat: true; onTriggered: pollUptime.running = true }
    Timer { interval: 3000;  running: true; repeat: true; onTriggered: pollCpu.running = true }
    Timer { interval: 5000;  running: true; repeat: true; onTriggered: pollMem.running = true }
    Timer { interval: 3000;  running: true; repeat: true; onTriggered: pollGpu.running = true }
    Timer { interval: 5000;  running: true; repeat: true; onTriggered: pollNvidia.running = true }
    Timer { interval: 600000; running: true; repeat: true; onTriggered: { pollWeather.running = true; pollSysinfo.running = true; } }
    Timer { interval: 2000;  running: true; repeat: true; onTriggered: pollBrightness.running = true }
    Timer { interval: 5000;  running: true; repeat: true; onTriggered: { pollCpuProfile.running = true; pollShift.running = true; pollFan.running = true; pollTurbo.running = true; pollKbd.running = true; pollCaffeine.running = true; } }
    Timer { interval: 10000; running: true; repeat: true; onTriggered: { pollNotif.running = true; pollDnd.running = true; } }
    Timer { interval: 2000;  running: true; repeat: true; onTriggered: pollNet.running = true }
    Timer { interval: 3000;  running: true; repeat: true; onTriggered: pollKbLayout.running = true }
    Timer { interval: 60000; running: true; repeat: true; onTriggered: pollQuickApps.running = true }

    // ---- cpu/gpu temperature (streaming interno, nessun timer extra) ----
    // Nota: gpu_temp.sh e cpu_temp.sh sono one-shot; le uniamo al poll cpu/gpu.
    Process { id: pollCpuTemp; command: ["sh", "-c", root.scriptDir + "/cpu_temp.sh"]; stdout: StdioCollector { onStreamFinished: root.cpuTemp = this.text.trim() } }
    Process { id: pollGpuTemp; command: ["sh", "-c", root.scriptDir + "/gpu_temp.sh"]; stdout: StdioCollector { onStreamFinished: root.gpuTemp = this.text.trim() } }
    Timer { interval: 3000; running: true; repeat: true; onTriggered: { pollCpuTemp.running = true; pollGpuTemp.running = true; } }

    // ---- audio (streaming event-driven) ----
    Process {
        id: audioProc
        command: ["sh", "-c", root.scriptDir + "/audio_listener.sh"]
        running: true
        stdout: SplitParser {
            onRead: (data) => {
                var o = JSON.parse(data);
                root.volume = o.vol;
                root.muted = (o.muted === "true" || o.muted === true);
                root.audioKind = o.kind;
            }
        }
    }

    // ---- cava (streaming) ----
    Process {
        id: cavaProc
        command: ["sh", "-c", root.scriptDir + "/cava.sh"]
        running: true
        stdout: SplitParser {
            onRead: (data) => {
                root.cava = JSON.parse(data);
            }
        }
    }
}
