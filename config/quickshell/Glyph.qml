// ============================================================
//  NEO — Glyph.qml · icona Nerd Font centrata nel suo riquadro.
// ============================================================
import QtQuick

Text {
    font.family: Ui.mono
    font.pixelSize: 16
    color: Theme.on_surface_variant
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    Behavior on color { ColorAnimation { duration: Ui.durFast } }
}
