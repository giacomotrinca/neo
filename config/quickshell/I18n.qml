// ============================================================
//  NEO — I18n.qml · lingua dell'interfaccia.
//  Ordine: NEO_LANG, poi il locale di sistema. it* → it, resto → en.
// ============================================================
pragma Singleton

import QtQuick
import Quickshell
import "i18n/En.js" as En
import "i18n/It.js" as It

Singleton {
    id: root

    readonly property string lang: {
        var forced = Quickshell.env("NEO_LANG");
        var name = (forced && String(forced).length > 0) ? String(forced) : Qt.locale().name;
        return name.toLowerCase().indexOf("it") === 0 ? "it" : "en";
    }
    readonly property var strings: root.lang === "it" ? It.strings : En.strings
    // il locale Qt segue la lingua scelta, non solo LC_TIME
    readonly property var qtLocale: Qt.locale(root.lang)

    function t(key, a, b) {
        var s = root.strings[key];
        if (s === undefined) return key;
        s = String(s);
        if (a !== undefined) s = s.replace("%1", a);
        if (b !== undefined) s = s.replace("%2", b);
        return s;
    }

    // quanto tempo fa: "ora" / "5 min fa" / "2 h fa" / "1 g fa" (epoch in secondi)
    function ago(at, now) {
        var m = Math.max(0, Math.floor((now - at) / 60));
        if (m < 1) return t("time.now");
        if (m < 60) return t("time.agoMin", m);
        if (m < 1440) return t("time.agoHours", Math.floor(m / 60));
        return t("time.agoDays", Math.floor(m / 1440));
    }

    // secondi → "2 g 3 h" / "1 h 20 min" / "45 min"
    function uptime(sec) {
        var s = Math.max(0, Math.floor(Number(sec) || 0));
        var d = Math.floor(s / 86400);
        var h = Math.floor((s % 86400) / 3600);
        var m = Math.floor((s % 3600) / 60);
        if (d > 0) return t("time.days", d, h);
        if (h > 0) return t("time.hours", h, m);
        return t("time.minutes", m);
    }
}
