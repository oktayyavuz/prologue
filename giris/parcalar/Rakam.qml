import QtQuick

// Saatin tek hanesi: değişince eskisi yukarı kayar, yenisi alttan gelir.
Item {
    id: r
    property string deger: "0"
    property real boy: 300
    property color renk: "white"
    property bool hareket: false
    property string eski: deger
    property real kayma: 1

    FontMetrics { id: olcu; font: simdiki.font }
    width: Math.ceil(olcu.advanceWidth("0"))
    height: Math.round(boy * 0.9)
    clip: kayma < 1

    onDegerChanged: {
        if (!hareket) { eski = deger; return; }
        kay.restart();
    }
    NumberAnimation { id: kay; target: r; property: "kayma"; from: 0; to: 1; duration: 700; easing.type: Easing.OutQuart; onFinished: r.eski = r.deger }

    component Hane: Text {
        width: r.width
        horizontalAlignment: Text.AlignHCenter
        anchors.verticalCenter: parent.verticalCenter
        font.family: "Anton"
        font.pixelSize: r.boy
        color: r.renk
        renderType: Text.QtRendering
        textFormat: Text.PlainText
    }
    Hane { id: simdiki; text: r.deger; anchors.verticalCenterOffset: (1 - r.kayma) * r.height * 1.1 }
    Hane { text: r.eski; visible: r.kayma < 1; anchors.verticalCenterOffset: -r.kayma * r.height * 1.1 }
}
