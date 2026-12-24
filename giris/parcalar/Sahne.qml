import QtQuick
import QtMultimedia

// Tek sahne: önce ilk kare görünür, video hazır olunca üstüne yerleşir.
Item {
    id: s
    property string klasor
    property string video
    property bool oynat: true
    readonly property bool hazir: kare.status === Image.Ready || kare.status === Image.Error

    Image {
        id: kare
        anchors.fill: parent
        source: s.klasor ? s.klasor + "/kare.jpg" : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
    }
    VideoOutput {
        id: cikis
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
        opacity: 0
        Behavior on opacity { NumberAnimation { duration: 400 } }
        Connections {
            target: cikis.videoSink
            function onVideoFrameChanged() { if (oynatici.position > 0) cikis.opacity = 1; }
        }
    }
    MediaPlayer {
        id: oynatici
        source: s.video && s.klasor ? s.klasor + "/" + s.video : ""
        videoOutput: cikis
        loops: MediaPlayer.Infinite
        onSourceChanged: if (source.toString() && s.oynat) play()
        Component.onCompleted: if (source.toString() && s.oynat) play()
        onErrorOccurred: (hata, metin) => { console.warn("Prologue: video oynatılamadı:", metin); cikis.visible = false; }
    }
}
