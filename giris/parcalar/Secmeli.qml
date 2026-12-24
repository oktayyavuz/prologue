import QtQuick

// Tıklayınca yukarı doğru açılan liste (oturum, klavye, kullanıcı)
Item {
    id: s
    property var secenekler: []
    property int secili: 0
    property color renk: "white"
    property color vurgu: "white"
    property alias kalinlik: baslik.kalinlik
    property alias boy: baslik.boy
    property bool acik: false
    signal secildi(int sira)
    signal kapandi()

    implicitWidth: baslik.implicitWidth + (secenekler.length > 1 ? 22 : 0)
    implicitHeight: baslik.implicitHeight
    visible: secenekler.length > 0
    z: acik ? 100 : 0

    Dugme {
        id: baslik
        renk: s.renk
        yazi: s.secenekler[s.secili] ?? ""
        activeFocusOnTab: s.secenekler.length > 1
        enabled: s.secenekler.length > 1
        onTiklandi: s.acik = !s.acik
        Keys.onEscapePressed: olay => { olay.accepted = s.acik; s.acik = false; }
        Keys.onUpPressed: s.gez(-1)
        Keys.onDownPressed: s.gez(1)
        onActiveFocusChanged: if (!activeFocus) s.acik = false
    }
    function gez(yon) {
        const n = secenekler.length;
        if (n > 1) secildi((secili + yon + n) % n);
    }

    Canvas {
        id: ok
        visible: s.secenekler.length > 1
        width: 12; height: 8
        anchors { left: baslik.right; leftMargin: 10; verticalCenter: baslik.verticalCenter; verticalCenterOffset: 1 }
        opacity: baslik.opacity
        property color renk: s.renk
        onRenkChanged: requestPaint()
        rotation: s.acik ? 180 : 0
        onPaint: {
            const c = getContext("2d");
            c.reset(); c.strokeStyle = renk; c.lineWidth = 2; c.lineCap = "round"; c.lineJoin = "round";
            c.beginPath(); c.moveTo(1.5, 1.5); c.lineTo(6, 6); c.lineTo(10.5, 1.5); c.stroke();
        }
    }

    // Liste, taşmasın diye pencerenin en üst katmanında açılır
    property Item katman: null
    onVisibleChanged: if (!visible) acik = false
    onAcikChanged: {
        if (!acik) { if (baslik.activeFocus) kapandi(); return; }
        baslik.forceActiveFocus();
        let k = s;
        while (k.parent) k = k.parent;
        katman = k;
        const y = s.mapToItem(k, 0, 0);
        kutu.x = Math.max(16, Math.min(y.x - 18, k.width - kutu.width - 16));
        kutu.y = y.y - kutu.height - 10 > 16 ? y.y - kutu.height - 10 : y.y + s.height + 10;
    }
    MouseArea {
        visible: s.acik
        parent: s.katman ?? s
        anchors.fill: parent
        z: 90
        onClicked: s.acik = false
    }
    Rectangle {
        id: kutu
        parent: s.katman ?? s
        z: 100
        visible: s.acik
        width: sutun.implicitWidth
        height: s.secenekler.length * 42 + 16
        radius: 12
        color: "#101114"
        Column {
        id: sutun
            y: 8
            Repeater {
                model: s.secenekler
                delegate: Rectangle {
                    id: satir
                    required property int index
                    required property string modelData
                    width: Math.max(220, yazi.implicitWidth + 58)
                    height: 42
                    color: f.containsMouse ? "#22252b" : "transparent"
                    Rectangle { x: 16; anchors.verticalCenter: parent.verticalCenter; width: 4; height: 16; color: s.vurgu; visible: satir.index === s.secili; transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -0.3, 0, 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) } }
                    Metin { id: yazi; x: 34; anchors.verticalCenter: parent.verticalCenter; text: satir.modelData; color: "white"; font.pixelSize: 16 }
                    MouseArea { id: f; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { s.acik = false; s.secildi(satir.index); } }
                }
            }
        }
    }
}
