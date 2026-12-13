// ============================================================
//  NEO — WheelSteps.qml · rotella e touchpad → scatti interi.
//  Il touchpad manda decine di eventi minuscoli: si accumulano fino a
//  uno scatto di rotella (120). `cooldown` limita le azioni discrete.
// ============================================================
import QtQuick

QtObject {
    id: root
    property int cooldown: 0
    property real pending: 0
    property double lastEvent: 0
    property double lastStep: 0
    signal step(int dir)

    function feed(delta) {
        var now = Date.now();
        if (now - lastEvent > 300 || delta * pending < 0) pending = 0;
        lastEvent = now;
        pending += delta;
        while (Math.abs(pending) >= 120) {
            var dir = pending > 0 ? 1 : -1;
            pending -= dir * 120;
            if (cooldown > 0 && now - lastStep < cooldown) continue;
            lastStep = now;
            root.step(dir);
        }
    }
}
