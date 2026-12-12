// ============================================================
//  NEO — Label.qml · testo dell'interfaccia (Inter, cifre tabellari).
// ============================================================
import QtQuick

Text {
    property bool dim: false
    font.family: Ui.sans
    font.pixelSize: 13
    font.features: Ui.tabular
    color: dim ? Theme.on_surface_variant : Theme.on_surface
    elide: Text.ElideRight
    textFormat: Text.PlainText
}
