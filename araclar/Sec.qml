import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs

// Sahne seçme penceresi. Seçilenler çalıştırana satır satır yazılır, sistem işini o yapar.
ApplicationWindow {
    id: p
    width: 1180
    height: 780
    minimumWidth: 760
    minimumHeight: 520
    visible: true
    title: "Prologue"
    color: "#101114"

    readonly property var arg: Qt.application.arguments.slice(-4)
    readonly property string kitaplik: arg[0]
    readonly property bool tr: arg[3] === "tr"
    property var ogeler: []
    property var secili: []
    property string arama: ""
    property string etiket: ""
    readonly property var etiketler: { const s = {}; ogeler.forEach(o => (o.etiketler || []).forEach(e => s[e] = (s[e] || 0) + 1)); return Object.keys(s).sort((a, b) => s[b] - s[a]).slice(0, 9); }
    readonly property var gorunen: ogeler.filter(o => (!etiket || (o.etiketler || []).includes(etiket)) && (!arama || o.ad.toLocaleLowerCase(Qt.locale()).includes(arama.toLocaleLowerCase(Qt.locale()))))

    function oku(yol) {
        const x = new XMLHttpRequest();
        try { x.open("GET", encodeURI("file://" + yol).replace(/#/g, "%23").replace(/\?/g, "%3F"), false); x.send(); return x.responseText; } catch (e) { return ""; }
    }
    function adi(yol) { return yol.split("/").pop().replace(/\.[^.]+$/, ""); }
    function adres(yol) { return "file://" + yol.split("/").map(encodeURIComponent).join("/"); }
    function resimMi(yol) { return /\.(jpe?g|png|webp|bmp|avif|jxl)$/i.test(yol); }
    function degistir(yol) {
        const i = secili.indexOf(yol);
        secili = i >= 0 ? secili.filter(y => y !== yol) : secili.concat([yol]);
    }
    function ekle(yol, basa) {
        if (!ogeler.some(o => o.yol === yol)) { const o = { ad: adi(yol), yol: yol, kapak: resimMi(yol) ? yol : "", video: !resimMi(yol), etiketler: [] }; ogeler = basa ? [o].concat(ogeler) : ogeler.concat([o]); }
    }

    Component.onCompleted: {
        let l = [];
        try {
            l = JSON.parse(oku(kitaplik + "/kitaplik.json")).ogeler.map(o => ({
                ad: o.ad, yol: kitaplik + "/medya/" + o.dosya, kapak: o.kapak ? kitaplik + "/onizleme/" + o.kapak : "", video: o.tur === "video", etiketler: o.etiketler || [] }));
        } catch (e) { }
        l.push({ ad: "Ember", yol: arg[1] + "/ember.mp4", kapak: arg[1] + "/ember.jpg", video: true, etiketler: [] });
        ogeler = l;
        const s = oku(arg[2]).split("\n").map(y => y.split("::")[0]).filter(y => y);
        s.forEach(y => ekle(y, true));
        secili = s.length ? s : [];
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        ColumnLayout {
            Layout.margins: 24
            Layout.bottomMargin: 14
            spacing: 14
            RowLayout {
                spacing: 16
                Label { text: p.tr ? "Sahneni seç" : "Pick your scenes"; color: "white"; font { pixelSize: 26; weight: Font.Bold } }
                Item { Layout.fillWidth: true }
                TextField { id: ara; Layout.preferredWidth: 260; placeholderText: p.tr ? "Ara" : "Search"; onTextChanged: p.arama = text; focus: true }
                Button { text: p.tr ? "Dosya ekle…" : "Add file…"; onClicked: dosya.open() }
            }
            Label { text: p.tr ? "Seçtiğin ilk sahne bilgisayar açılırken görünür. Diğerleri giriş ekranında sırayla döner." : "The first one plays while the computer boots. The rest take turns on the login screen."; color: "#b9bdc6"; font.pixelSize: 15; Layout.fillWidth: true; wrapMode: Text.Wrap }
            Flow {
                visible: p.etiketler.length > 1
                Layout.fillWidth: true
                spacing: 8
                Repeater {
                    model: [""].concat(p.etiketler)
                    delegate: Rectangle {
                        required property string modelData
                        readonly property bool acik: p.etiket === modelData
                        width: yaz.implicitWidth + 26; height: 32; radius: 8
                        color: acik ? "white" : ust.containsMouse ? "#2b2e36" : "#1d1f25"
                        Label { id: yaz; anchors.centerIn: parent; color: parent.acik ? "#101114" : "#e4e6ea"; font.pixelSize: 14; text: parent.modelData ? (parent.modelData.length < 4 ? parent.modelData.toUpperCase() : parent.modelData.charAt(0).toLocaleUpperCase(Qt.locale()) + parent.modelData.slice(1)) : (p.tr ? "Hepsi" : "All") }
                        MouseArea { id: ust; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: p.etiket = parent.modelData }
                    }
                }
            }
        }

        GridView {
            id: izgara
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 18
            Layout.rightMargin: 6
            clip: true
            readonly property int sutun: Math.max(2, Math.floor((width - 14) / 260))
            cellWidth: Math.floor((width - 14) / sutun)
            cellHeight: Math.round((cellWidth - 12) * 9 / 16) + 44
            model: p.gorunen
            ScrollBar.vertical: ScrollBar { }
            delegate: Item {
                id: kart
                required property var modelData
                readonly property int sira: p.secili.indexOf(modelData.yol)
                width: izgara.cellWidth; height: izgara.cellHeight
                Rectangle {
                    id: cerceve
                    x: 6; y: 6
                    width: parent.width - 12; height: Math.round(width * 9 / 16)
                    color: "#1d1f25"
                    Image { anchors.fill: parent; source: kart.modelData.kapak ? p.adres(kart.modelData.kapak) : ""; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: 480; opacity: kart.sira >= 0 || !p.secili.length || fare.containsMouse ? 1 : 0.55; Behavior on opacity { NumberAnimation { duration: 140 } } }
                    Label { visible: !kart.modelData.kapak; anchors.centerIn: parent; color: "#8a8f9a"; text: kart.modelData.video ? "Video" : (p.tr ? "Resim" : "Image") }
                    Rectangle { anchors.fill: parent; color: "transparent"; border { width: 3; color: "white" } visible: kart.sira >= 0 }
                    Rectangle {
                        visible: kart.sira >= 0
                        height: 30; width: Math.max(30, no.implicitWidth + 18); color: "white"
                        Label { id: no; anchors.centerIn: parent; color: "#101114"; font { pixelSize: 14; weight: Font.Bold } text: kart.sira === 0 ? (p.tr ? "1, açılış" : "1, boot") : String(kart.sira + 1) }
                    }
                }
                Label { anchors { top: cerceve.bottom; left: cerceve.left; right: cerceve.right; topMargin: 7 } text: kart.modelData.ad; color: "#e4e6ea"; elide: Text.ElideRight; font.pixelSize: 14 }
                MouseArea { id: fare; anchors.fill: cerceve; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: p.degistir(kart.modelData.yol) }
            }
            Label { anchors.centerIn: parent; visible: izgara.count === 0; color: "#b9bdc6"; font.pixelSize: 16; text: p.tr ? "Bu aramada sahne yok" : "Nothing matches" }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 72
            color: "#17181d"
            RowLayout {
                anchors { fill: parent; leftMargin: 24; rightMargin: 24 }
                spacing: 12
                Label { Layout.fillWidth: true; color: "#e4e6ea"; font.pixelSize: 15; elide: Text.ElideRight
                    text: !p.secili.length ? (p.tr ? "Henüz sahne seçmedin" : "No scene picked yet") : p.tr ? p.secili.length + " sahne seçili. Uygularken yönetici parolası istenir." : p.secili.length + (p.secili.length > 1 ? " scenes" : " scene") + " picked. You will be asked for the admin password." }
                Button { visible: p.secili.length > 0; text: p.tr ? "Seçimi temizle" : "Clear"; onClicked: p.secili = [] }
                Button {
                    enabled: p.secili.length > 0; highlighted: true; text: p.tr ? "Uygula" : "Apply"
                    onClicked: {
                        p.secili.forEach(y => { const o = p.ogeler.find(o => o.yol === y); console.info("PROLOGUE_SECIM " + y + "::" + (o ? o.ad : p.adi(y)).replace(/[\n\r]/g, " ")); });
                        Qt.quit();
                    }
                }
            }
        }
    }

    FileDialog {
        id: dosya
        fileMode: FileDialog.OpenFiles
        nameFilters: [(p.tr ? "Video ve resim" : "Videos and images") + " (*.mp4 *.mkv *.webm *.mov *.gif *.jpg *.jpeg *.png *.webp *.avif)"]
        onAccepted: selectedFiles.forEach(u => { const y = decodeURIComponent(String(u).replace(/^file:\/\//, "")); p.ekle(y, true); if (p.secili.indexOf(y) < 0) p.degistir(y); })
    }
}
