import QtQuick

// Parola alanı: her harf, sahnedeki kesimle aynı eğimde bir çentik olarak görünür.
Rectangle {
    id: p
    property alias metin: giris.text
    property alias alan: giris
    property color vurgu: "white"
    property string ipucu
    property bool goster: false
    property bool mesgul: false
    signal gonder()

    height: 60
    radius: 14
    color: "#e6101114"
    border { width: 2; color: giris.activeFocus ? vurgu : "transparent" }

    function salla() { sallama.restart(); }
    transform: Translate { id: kay }
    SequentialAnimation {
        id: sallama
        NumberAnimation { target: kay; property: "x"; to: -14; duration: 45 }
        NumberAnimation { target: kay; property: "x"; to: 12; duration: 70 }
        NumberAnimation { target: kay; property: "x"; to: -7; duration: 70 }
        NumberAnimation { target: kay; property: "x"; to: 0; duration: 110; easing.type: Easing.OutQuad }
    }

    TextInput {
        id: giris
        anchors { left: parent.left; right: gozluk.left; leftMargin: 22; rightMargin: 12; verticalCenter: parent.verticalCenter }
        clip: true
        focus: true
        echoMode: p.goster ? TextInput.Normal : TextInput.Password
        color: p.goster ? "white" : "transparent"
        selectionColor: p.goster ? "#50ffffff" : "transparent"
        selectedTextColor: color
        font { family: "Onest"; pixelSize: 20 }
        cursorVisible: false
        cursorDelegate: Item {}
        maximumLength: 512
        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
        Accessible.name: p.ipucu
        onAccepted: p.gonder()
        Metin { visible: !giris.text; text: p.ipucu; color: "#a8ffffff"; anchors.verticalCenter: parent.verticalCenter; font.pixelSize: 18 }
    }
    Item {
        anchors.fill: giris
        clip: true
        visible: !p.goster
        Row {
            id: centikler
            height: parent.height
            spacing: 8
            x: Math.min(4, parent.width - width - 12)
            Repeater {
                model: giris.text.length
                delegate: Rectangle {
                    id: c
                    width: 7; height: 22
                    anchors.verticalCenter: parent.verticalCenter
                    color: p.vurgu
                    transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -0.2, 0, 3, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                    NumberAnimation on scale { from: 0.2; to: 1; duration: 140; easing.type: Easing.OutBack }
                }
            }
        }
    }
    Rectangle {
        id: imlec
        visible: giris.activeFocus
        x: giris.x + (p.goster ? giris.cursorRectangle.x : giris.text.length ? Math.min(centikler.x + centikler.width + 6, giris.width - 4) : -6)
        anchors.verticalCenter: parent.verticalCenter
        width: 2; height: 24
        color: p.vurgu
        SequentialAnimation on opacity {
            loops: Animation.Infinite
            running: giris.activeFocus
            PropertyAction { value: 1 }
            PauseAnimation { duration: 550 }
            PropertyAction { value: 0 }
            PauseAnimation { duration: 450 }
        }
    }
    Dugme {
        id: gozluk
        property string goruntuleYazi
        property string gizleYazi
        anchors { right: git.left; rightMargin: 16; verticalCenter: parent.verticalCenter }
        visible: giris.text.length > 0
        width: visible ? implicitWidth : 0
        boy: 15
        yazi: p.goster ? p.gizle : p.goruntule
        onTiklandi: { p.goster = !p.goster; giris.forceActiveFocus(); }
    }
    property string goruntule
    property string gizle

    Rectangle {
        id: git
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom; margins: 7 }
        width: 58
        radius: 9
        color: p.vurgu
        opacity: p.mesgul ? 0.5 : 1
        Canvas {
            anchors.centerIn: parent
            width: 22; height: 18
            onPaint: {
                const c = getContext("2d");
                c.reset(); c.strokeStyle = "#101114"; c.lineWidth = 2.6; c.lineCap = "round"; c.lineJoin = "round";
                c.beginPath(); c.moveTo(2, 9); c.lineTo(19, 9); c.moveTo(12, 2.5); c.lineTo(19, 9); c.lineTo(12, 15.5); c.stroke();
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: p.gonder() }
    }
}
