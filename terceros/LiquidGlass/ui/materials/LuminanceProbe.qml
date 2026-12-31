import QtQuick
import "vibrancy.js" as Vibrancy

// Measures what a glass surface shows: an 8x8 grab of the surface's own shader pass, read back
// on the CPU. It samples at most four times per second and only after frames that someone else
// caused, so an idle window stays at zero frames and two probes never wake each other up.
Canvas {
    id: probe

    required property Item target
    property real luminance: -1
    property bool darkLabels: false
    property bool busy: false
    property string pending: ""
    property real startedAt: 0

    width: 8
    height: 8
    visible: false

    function schedule() {
        // A grab only completes on a rendered frame; one that never answered must not freeze every probe.
        // Checked here, on frames, because a QML Timer runs on the animation driver and would wake the window.
        if (busy && Date.now() - startedAt > 2000) {
            pending = ""
            finish()
        }
        if (!busy && !Vibrancy.busy())
            throttle.start()
    }
    function sample() {
        if (busy || !target.visible)
            return
        busy = true
        startedAt = Date.now()
        Vibrancy.begin()
        if (!target.grabToImage(result => probe.read(result.url), Qt.size(width, height)))
            finish()
    }
    function read(url) {
        if (!busy)
            return   // answered after schedule() gave up on it
        pending = url
        loadImage(url)
        if (isImageLoaded(url))
            consume()
    }
    function consume() {
        const lum = Vibrancy.luminance(getContext("2d").createImageData(pending).data)
        unloadImage(pending)
        pending = ""
        if (lum >= 0) {
            darkLabels = Vibrancy.darkLabels(lum, luminance >= 0 && darkLabels)
            luminance = lum
        }
        finish()
    }
    function finish() {
        busy = false
        Vibrancy.end()
    }

    onImageLoaded: if (pending !== "" && isImageLoaded(pending)) consume()
    Component.onCompleted: schedule()
    Component.onDestruction: if (busy) Vibrancy.end()

    Timer { id: throttle; interval: 250; onTriggered: probe.sample() }
}
