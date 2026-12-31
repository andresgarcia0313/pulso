import QtQuick
import QtQuick.Effects
import "glassgeometry.js" as Geometry

// Shared backdrop for every glass surface over `source`: one sharp texture for the lens and one
// blurred texture for frost. Both refresh only when the source changes; surfaces just sample them.
Item {
    id: root

    required property Item source
    // Optional band of `source` to capture (its own coordinates). A content layer only needs the
    // strip under the toolbar, which keeps its textures and blur small.
    property rect region
    // Surfaces outside `source` that refract it (menus, sibling panels) add their rect to the band
    // while visible, so one capture serves all of them. `onDemand` captures nothing until asked.
    property bool onDemand: false
    property var demands: []
    readonly property bool demandable: onDemand || region.width > 0 && region.height > 0
    readonly property rect extent: demandable ? Geometry.unite([region].concat(demands.map(d => d.rect)))
                                              : Qt.rect(0, 0, 0, 0)
    readonly property bool partial: extent.width > 0 && extent.height > 0
    readonly property bool active: Materials.backdropBlur && (partial || !onDemand)
    readonly property alias sharp: sharpTexture
    readonly property alias texture: blurred

    x: source.x + (partial ? extent.x : 0)
    y: source.y + (partial ? extent.y : 0)
    width: partial ? extent.width : source.width
    height: partial ? extent.height : source.height

    // `r` is in `source` coordinates; it snaps to a 16 px grid so small moves reuse the capture.
    function demand(owner, r) {
        const snapped = Geometry.snapOut(r, 16, source.width, source.height)
        const mine = demands.find(d => d.owner === owner)
        if (mine ? snapped && Geometry.sameRect(mine.rect, snapped) : !snapped)
            return
        const rest = demands.filter(d => d.owner !== owner)
        demands = snapped ? rest.concat([{ owner: owner, rect: snapped }]) : rest
    }
    function release(owner) {
        if (demands.some(d => d.owner === owner))
            demands = demands.filter(d => d.owner !== owner)
    }
    // Surfaces that already tracked their region this frame must see the new band too; deferred so a
    // surface that asks for coverage during the sync never re-enters this binding.
    onExtentChanged: Qt.callLater(Theme.syncRequested)

    // Only the window's main backdrop reports the renderer; scene backdrops created later would
    // briefly read "Unknown" and switch every surface to the fallback.
    Binding {
        when: Theme.backdrop === root
        target: Theme
        property: "gpuEffects"
        value: root.GraphicsInfo.api !== GraphicsInfo.Software && root.GraphicsInfo.api !== GraphicsInfo.Unknown
    }

    ShaderEffectSource {
        id: sharpTexture
        anchors.fill: parent
        visible: false
        sourceItem: root.active ? root.source : null
        sourceRect: root.partial ? root.extent : Qt.rect(0, 0, 0, 0)
        textureSize: Qt.size(Math.ceil(width * Materials.sharpScale * Screen.devicePixelRatio),
                             Math.ceil(height * Materials.sharpScale * Screen.devicePixelRatio))
    }

    MultiEffect {
        id: blur
        // Sized to the reduced resolution so every blur pass runs small.
        width: Math.ceil(root.width * Materials.backdropScale)
        height: Math.ceil(root.height * Materials.backdropScale)
        source: sharpTexture
        visible: root.active
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1
        blurMax: Materials.blurMax * Materials.backdropScale
    }

    ShaderEffectSource {
        id: blurred
        anchors.fill: parent
        visible: false
        hideSource: true
        sourceItem: blur
        textureSize: Qt.size(blur.width, blur.height)
    }
}
