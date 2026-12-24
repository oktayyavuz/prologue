import QtQuick

// Yalnız yazıdan oluşan düğme; üstüne gelince ya da klavyeyle seçilince altı çizilir.
Item {
    id: d
    property alias yazi: m.text
    property alias kalinlik: m.kalinlik
    property alias boy: m.font.pixelSize
    property color renk: "white"
    signal tiklandi()

    implicitWidth: m.implicitWidth
    implicitHeight: m.implicitHeight + 16
    activeFocusOnTab: true
    opacity: fare.containsMouse || activeFocus ? 1 : 0.78
    Behavior on opacity { NumberAnimation { duration: 120 } }

    Keys.onReturnPressed: tiklandi()
    Keys.onEnterPressed: tiklandi()
    Keys.onSpacePressed: tiklandi()
    Accessible.role: Accessible.Button
    Accessible.name: yazi

    Metin { id: m; anchors.centerIn: parent; color: d.renk; font.pixelSize: 19 }
    Rectangle {
        anchors { left: m.left; right: m.right; top: m.bottom; topMargin: 2 }
        height: 2
        color: d.renk
        visible: fare.containsMouse || d.activeFocus
    }
    MouseArea {
        id: fare
        anchors { fill: parent; margins: -6 }
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: d.tiklandi()
    }
}
