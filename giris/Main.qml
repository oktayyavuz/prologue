import QtQuick
import QtQuick.Effects
import "parcalar"
import "sahneler/sahneler.js" as Sahneler

Rectangle {
    id: kok
    width: 1920
    height: 1080
    color: "black"

    FontLoader { source: "yazi/Onest.ttf" }
    FontLoader { source: "yazi/Anton.ttf" }

    // ---- ayarlar ----
    function ayar(ad, yoksa) {
        const v = typeof config !== "undefined" && config ? config[ad] : undefined;
        return v === undefined || v === null || String(v) === "" ? yoksa : String(v);
    }
    readonly property real o: Math.max(0.6, Math.min(width / 1920, height / 1080))
    readonly property bool sakin: ayar("hareketAzalt", "false") === "true"
    readonly property string dil: ayar("dil", Qt.locale().name.slice(0, 2)) === "tr" ? "tr" : "en"
    readonly property var yerel: Qt.locale(dil === "tr" ? "tr_TR" : "en_US")
    readonly property var soz: dil === "tr" ? ({
        parola: "Parola", goster: "Göster", gizle: "Gizle", yanlis: "Parola yanlış, bir daha dene", caps: "Caps Lock açık",
        bakiliyor: "Giriş yapılıyor", uyut: "Uyut", yeniden: "Yeniden başlat", kapat: "Kapat",
        yenidenSoru: "Yeniden başlatılsın mı?", kapatSoru: "Bilgisayar kapatılsın mı?", evet: "Evet", vazgec: "Vazgeç", kullanici: "Kullanıcı adı", sahne: "Sahneyi değiştir"
    }) : ({
        parola: "Password", goster: "Show", gizle: "Hide", yanlis: "Wrong password, try again", caps: "Caps Lock is on",
        bakiliyor: "Signing in", uyut: "Sleep", yeniden: "Restart", kapat: "Shut down",
        yenidenSoru: "Restart the computer?", kapatSoru: "Shut down the computer?", evet: "Yes", vazgec: "Cancel", kullanici: "Username", sahne: "Change scene"
    })
    readonly property bool anaEkran: typeof primaryScreen === "undefined" || primaryScreen

    // ---- sahneler ----
    readonly property var liste: Sahneler.liste
    property int sira: 0
    property int gosterilen: -1
    readonly property var sahne: liste[Math.max(0, gosterilen)] ?? ({ ad: "", taraf: "sol", acik: false, vurgu: "#f2f2f2" })
    property var on: a
    readonly property var arka: on === a ? b : a
    property bool cikis: false

    property color vurgu: ayar("vurgu", sahne.vurgu)
    readonly property bool sagda: ayar("taraf", sahne.taraf) === "sag"
    readonly property color yaziRengi: sahne.acik ? "#111214" : "white"
    Behavior on vurgu { enabled: !kok.sakin; ColorAnimation { duration: 600 } }

    function sahneAc(i) {
        if (!liste.length || gecis.running || bekleyen >= 0) return;
        sira = (i + liste.length) % liste.length;
        bekleyen = sira;
        arka.video = "";
        arka.klasor = Qt.resolvedUrl("sahneler/" + liste[sira].no);
        arka.video = sakin ? "" : liste[sira].video;
        if (arka.hazir) gecisBasla();
    }
    property int bekleyen: -1
    function gecisBasla() {
        if (bekleyen < 0) return;
        gosterilen = bekleyen;
        bekleyen = -1;
        kesit.ilerleme = 0;
        kesit.visible = true;
        gecis.start();
    }
    function cik() {
        gecis.stop();
        cikis = true;
        kesit.ilerleme = 0;
        kesit.visible = true;
        gecis.start();
    }

    Item {
        id: zemin
        anchors.fill: parent
        Sahne { id: a; anchors.fill: parent; visible: kok.on === a || kesit.visible; onHazirChanged: if (hazir && kok.arka === a) kok.gecisBasla() }
        Sahne { id: b; anchors.fill: parent; visible: kok.on === b || kesit.visible; onHazirChanged: if (hazir && kok.arka === b) kok.gecisBasla() }
        Rectangle { id: siyah; anchors.fill: parent; color: "black"; visible: false }
        ShaderEffect {
            id: kesit
            anchors.fill: parent
            visible: false
            property real ilerleme: 0
            property real genislik: width
            property real yukseklik: height
            property var eski: ShaderEffectSource { hideSource: true; sourceItem: kesit.visible ? kok.on : null }
            property var yeni: ShaderEffectSource { hideSource: true; sourceItem: kesit.visible ? (kok.cikis ? siyah : kok.arka) : null }
            fragmentShader: "parcalar/kesit.frag.qsb"
        }
        NumberAnimation {
            id: gecis
            target: kesit
            property: "ilerleme"
            from: 0; to: 1
            duration: kok.sakin ? 1 : 1300
            onFinished: {
                if (kok.cikis) return;
                const eskisi = kok.on;
                kok.on = kok.arka;
                kesit.visible = false;
                eskisi.video = "";
                eskisi.klasor = "";
            }
        }
    }
    // Yazının durduğu tarafı okunur tutar
    Rectangle {
        anchors.fill: parent
        opacity: kok.cikis ? 0 : kok.giriste ? 0.72 : 0.5
        Behavior on opacity { NumberAnimation { duration: 400 } }
        readonly property color ton: kok.sahne.acik ? "white" : "black"
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: kok.sagda ? "transparent" : kok.zeminTonu }
            GradientStop { position: kok.sagda ? 0.4 : 0.6; color: "transparent" }
            GradientStop { position: 1; color: kok.sagda ? kok.zeminTonu : "transparent" }
        }
    }
    readonly property color zeminTonu: sahne.acik ? "#d8ffffff" : "#d8000000"
    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 170 * kok.o
        visible: kok.anaEkran
        opacity: kok.giriste && !kok.cikis ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 300 } }
        gradient: Gradient {
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 1; color: "#c8000000" }
        }
    }
    Timer {
        interval: Math.max(5, Number(kok.ayar("sahneSuresi", "60"))) * 1000
        running: Number(kok.ayar("sahneSuresi", "60")) > 0 && kok.liste.length > 1 && !kok.giriste && !kok.cikis
        repeat: true
        onTriggered: kok.sahneAc(kok.sira + 1)
    }

    // ---- bekleme / giriş ----
    property bool giriste: false
    property string durum: ""
    property bool hata: false
    property bool mesgul: false
    property string onay: ""

    function uyan() { bosta.restart(); if (!giriste && anaEkran && !cikis) { giriste = true; parola.alan.forceActiveFocus(); } }
    function yat() { giriste = false; durum = ""; hata = false; onay = ""; parola.metin = ""; parola.goster = false; tuslar.forceActiveFocus(); }
    function gir() {
        if (mesgul || !kullanici.ad) return;
        mesgul = true; hata = false; durum = soz.bakiliyor;
        sddm.login(kullanici.ad, parola.metin, oturum.secili);
    }
    Timer { id: bosta; interval: Math.max(5, Number(kok.ayar("beklemeSuresi", "40"))) * 1000; onTriggered: if (kok.giriste && !kok.mesgul && Number(kok.ayar("beklemeSuresi", "40")) > 0) kok.yat() }

    Connections {
        target: typeof sddm !== "undefined" ? sddm : null
        function onLoginSucceeded() { kok.durum = ""; kok.cik(); }
        function onLoginFailed() {
            kok.mesgul = false; kok.hata = true; kok.durum = kok.soz.yanlis;
            parola.metin = ""; if (!kok.sakin) parola.salla(); kok.uyan(); parola.alan.forceActiveFocus();
        }
        function onInformationMessage(ileti) { if (ileti) { kok.uyan(); kok.hata = false; kok.durum = ileti; } }
    }

    Item {
        id: tuslar
        anchors.fill: parent
        focus: true
        // Bekleme ekranında basılan ilk harf kaybolmaz, parolaya yazılır.
        Keys.onPressed: olay => {
            if (kok.giriste || !kok.anaEkran) return;
            if ([Qt.Key_Shift, Qt.Key_Control, Qt.Key_Alt, Qt.Key_AltGr, Qt.Key_Meta, Qt.Key_CapsLock, Qt.Key_NumLock].includes(olay.key)) return;
            if (olay.key === Qt.Key_Left || olay.key === Qt.Key_Right) { kok.sahneAc(kok.sira + (olay.key === Qt.Key_Right ? 1 : -1)); olay.accepted = true; return; }
            kok.uyan();
            if (olay.text && olay.text >= " " && olay.key !== Qt.Key_Space && olay.key !== Qt.Key_Delete) parola.metin = olay.text;
            olay.accepted = true;
        }
    }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: kok.giriste ? Qt.ArrowCursor : Qt.BlankCursor
        property point ilk: Qt.point(-1, -1)
        onPositionChanged: fare => {
            if (ilk.x < 0) { ilk = Qt.point(fare.x, fare.y); return; }
            if (kok.giriste) bosta.restart();
            else if (Math.abs(fare.x - ilk.x) + Math.abs(fare.y - ilk.y) > 40) { ilk = Qt.point(-1, -1); kok.uyan(); }
        }
        onClicked: { ilk = Qt.point(-1, -1); kok.uyan(); parola.alan.forceActiveFocus(); }
    }

    // ---- saat ----
    property date simdi: new Date()
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: kok.simdi = new Date() }
    readonly property string saat: {
        let s = simdi.getHours();
        if (ayar("saat", "24") === "12") s = s % 12 || 12;
        return String(s).padStart(2, "0") + String(simdi.getMinutes()).padStart(2, "0");
    }

    Item {
        id: sutun
        visible: kok.anaEkran
        width: 460 * kok.o
        height: parent.height
        x: kok.sagda ? parent.width - width - 120 * kok.o : 120 * kok.o
        opacity: kok.cikis || kok.gosterilen < 0 ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: 350 } }
        Behavior on x { enabled: !kok.sakin && kok.gosterilen >= 0; NumberAnimation { duration: 900; easing.type: Easing.InOutQuart } }

        Item {
            id: saatKutu
            readonly property real boy: 400 * kok.o
            readonly property real oran: 0.36
            width: izgara.width; height: izgara.height
            transformOrigin: Item.TopLeft
            scale: kok.giriste ? oran : 1
            y: kok.giriste ? kullanici.y - height * oran - 64 * kok.o : (sutun.height - height) / 2 - 40 * kok.o
            Behavior on scale { NumberAnimation { duration: kok.sakin ? 0 : 520; easing.type: Easing.OutQuart } }
            Behavior on y { NumberAnimation { duration: kok.sakin ? 0 : 520; easing.type: Easing.OutQuart } }
            Grid {
                id: izgara
                columns: 2
                rowSpacing: 26 * kok.o
                columnSpacing: 10 * kok.o
                Repeater { model: 4; delegate: Rakam { required property int index; deger: kok.saat[index]; boy: saatKutu.boy; renk: kok.yaziRengi; hareket: !kok.sakin && kok.gosterilen >= 0 && !gecis.running } }
            }
        }
        Metin {
            id: tarih
            text: kok.simdi.toLocaleDateString(kok.yerel, "d MMMM dddd")
            color: kok.yaziRengi
            kalinlik: 600
            font.pixelSize: 30 * kok.o
            y: kok.giriste ? saatKutu.y + saatKutu.height * saatKutu.oran - height + 2 : saatKutu.y + saatKutu.height + 34 * kok.o
            x: kok.giriste ? saatKutu.width * saatKutu.oran + 24 * kok.o : 6 * kok.o
            Behavior on x { NumberAnimation { duration: kok.sakin ? 0 : 520; easing.type: Easing.OutQuart } }
            Behavior on y { NumberAnimation { duration: kok.sakin ? 0 : 520; easing.type: Easing.OutQuart } }
        }

        // ---- kullanıcı ve parola ----
        Item {
            id: kullanici
            readonly property var kisi: kisiler.count ? kisiler.itemAt(sirasi) : null
            readonly property bool yazarak: typeof userModel === "undefined" || userModel.count === 0
            property int sirasi: 0
            readonly property string ad: yazarak ? adGiris.text : (kisi?.ad ?? "")
            width: parent.width
            height: 72 * kok.o
            y: sutun.height * 0.53 - height
            opacity: kok.giriste ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 260 } }

            Repeater {
                id: kisiler
                model: typeof userModel !== "undefined" ? userModel : null
                delegate: Item {
                    required property int index
                    required property var model
                    readonly property string ad: model.name ?? ""
                    readonly property string tamAd: model.realName || ad
                    readonly property string resim: model.icon ?? ""
                }
                onCountChanged: kullanici.sirasi = Math.max(0, Math.min(count - 1, userModel.lastIndex))
            }
            Item {
                id: yuz
                width: parent.height; height: width
                visible: !kullanici.yazarak
                Rectangle { anchors.fill: parent; radius: 14; color: kok.vurgu }
                Metin {
                    anchors.centerIn: parent; color: "#101114"; kalinlik: 700; font.pixelSize: 26 * kok.o
                    text: (kullanici.kisi?.tamAd ?? "").split(" ").filter(k => k).map(k => k[0]).slice(0, 2).join("").toLocaleUpperCase(kok.yerel)
                    visible: yuzResim.status !== Image.Ready
                }
                Image { id: yuzResim; anchors.fill: parent; source: kullanici.kisi?.resim ?? ""; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(256, 256); mipmap: true; visible: false }
                Rectangle { id: yuzMaske; anchors.fill: parent; radius: 14; visible: false; layer.enabled: true }
                MultiEffect { anchors.fill: parent; source: yuzResim; visible: yuzResim.status === Image.Ready; maskEnabled: true; maskSource: yuzMaske; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
            }
            Metin {
                visible: !kullanici.yazarak && kisiler.count < 2
                x: yuz.width + 20 * kok.o
                width: parent.width - x
                anchors.verticalCenter: parent.verticalCenter
                text: kullanici.kisi?.tamAd ?? ""
                elide: Text.ElideRight
                color: kok.yaziRengi
                kalinlik: 650
                font.pixelSize: 30 * kok.o
            }
            Secmeli {
                visible: kisiler.count > 1
                x: yuz.width + 20 * kok.o
                anchors.verticalCenter: parent.verticalCenter
                renk: kok.yaziRengi; vurgu: kok.vurgu
                onKapandi: parola.alan.forceActiveFocus()
                kalinlik: 650; boy: 30 * kok.o
                secenekler: { const l = []; for (let i = 0; i < kisiler.count; i++) l.push(kisiler.itemAt(i)?.tamAd ?? ""); return l; }
                secili: kullanici.sirasi
                onSecildi: i => { kullanici.sirasi = i; parola.metin = ""; }
            }
            Rectangle {
                visible: kullanici.yazarak
                width: parent.width; height: 60; radius: 14; color: "#e6101114"
                border { width: 2; color: adGiris.activeFocus ? kok.vurgu : "transparent" }
                anchors.bottom: parent.bottom
                TextInput {
                    id: adGiris
                    anchors { fill: parent; leftMargin: 22; rightMargin: 22 }
                    verticalAlignment: TextInput.AlignVCenter
                    color: "white"; clip: true
                    font { family: "Onest"; pixelSize: 20 }
                    onAccepted: parola.alan.forceActiveFocus()
                    Metin { visible: !adGiris.text; text: kok.soz.kullanici; color: "#a8ffffff"; anchors.verticalCenter: parent.verticalCenter }
                }
            }
        }
        Parola {
            id: parola
            width: parent.width
            y: kullanici.y + kullanici.height + 22 * kok.o
            vurgu: kok.vurgu
            ipucu: kok.soz.parola
            goruntule: kok.soz.goster
            gizle: kok.soz.gizle
            mesgul: kok.mesgul
            opacity: kullanici.opacity
            visible: opacity > 0
            enabled: kok.giriste
            onGonder: kok.gir()
            onMetinChanged: { bosta.restart(); if (metin && kok.hata) { kok.hata = false; kok.durum = ""; } }
            Keys.onEscapePressed: kok.yat()
        }
        Metin {
            y: parola.y + parola.height + 16
            opacity: kullanici.opacity
            visible: opacity > 0 && text !== ""
            text: kok.durum || (typeof keyboard !== "undefined" && keyboard.capsLock ? kok.soz.caps : "")
            color: kok.yaziRengi
            kalinlik: kok.hata ? 650 : 500
            font.pixelSize: 17
        }
    }

    // ---- alt sıra ----
    Item {
        id: alt
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 120 * kok.o; rightMargin: 120 * kok.o; bottomMargin: 44 * kok.o }
        height: 40
        visible: kok.anaEkran && opacity > 0
        opacity: kok.giriste && !kok.cikis ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 260 } }

        Row {
            anchors { left: parent.left; verticalCenter: parent.verticalCenter }
            spacing: 40
            Secmeli {
                id: oturum
                vurgu: kok.vurgu
                onKapandi: parola.alan.forceActiveFocus()
                
                visible: oturumlar.count > 1
                secenekler: { const l = []; for (let i = 0; i < oturumlar.count; i++) l.push(oturumlar.itemAt(i)?.ad ?? ""); return l; }
                secili: typeof sessionModel !== "undefined" ? Math.max(0, sessionModel.lastIndex) : 0
                onSecildi: i => secili = i
                Repeater { id: oturumlar; model: typeof sessionModel !== "undefined" ? sessionModel : null; delegate: Item { required property var model; readonly property string ad: model.name ?? "" } }
            }
            Secmeli {
                vurgu: kok.vurgu
                onKapandi: parola.alan.forceActiveFocus()
                readonly property var kb: typeof keyboard !== "undefined" ? keyboard : null
                visible: (kb?.layouts?.length ?? 0) > 1
                secenekler: { const l = []; for (let i = 0; i < (kb?.layouts?.length ?? 0); i++) l.push(kb.layouts[i].longName); return l; }
                secili: kb?.currentLayout ?? 0
                onSecildi: i => kb.currentLayout = i
            }
            Dugme {
                visible: kok.liste.length > 1
                yazi: kok.soz.sahne
                onTiklandi: kok.sahneAc(kok.sira + 1)
            }
        }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 36
            visible: kok.onay === ""
            Dugme { visible: typeof sddm !== "undefined" && sddm.canSuspend; yazi: kok.soz.uyut; onTiklandi: { kok.yat(); sddm.suspend(); } }
            Dugme { visible: typeof sddm !== "undefined" && sddm.canReboot; yazi: kok.soz.yeniden; onTiklandi: { kok.onay = "yeniden"; evet.forceActiveFocus(); } }
            Dugme { visible: typeof sddm !== "undefined" && sddm.canPowerOff; yazi: kok.soz.kapat; onTiklandi: { kok.onay = "kapat"; evet.forceActiveFocus(); } }
        }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 28
            visible: kok.onay !== ""
            Metin { anchors.verticalCenter: parent.verticalCenter; color: "white"; text: kok.onay === "kapat" ? kok.soz.kapatSoru : kok.soz.yenidenSoru; font.pixelSize: 17 }
            Dugme { id: evet; renk: kok.vurgu; kalinlik: 700; yazi: kok.soz.evet; onTiklandi: { const k = kok.onay; kok.onay = ""; kok.cik(); if (k === "kapat") sddm.powerOff(); else sddm.reboot(); } Keys.onEscapePressed: { kok.onay = ""; parola.alan.forceActiveFocus(); } }
            Dugme { yazi: kok.soz.vazgec; onTiklandi: { kok.onay = ""; parola.alan.forceActiveFocus(); } }
        }
    }

    Component.onCompleted: { sahneAc(0); tuslar.forceActiveFocus(); }
}
