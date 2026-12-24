import QtQuick

Text {
    property real kalinlik: 500
    font.family: "Onest"
    font.pixelSize: 18
    font.variableAxes: ({ "wght": kalinlik })
    textFormat: Text.PlainText
    renderType: Text.QtRendering
}
