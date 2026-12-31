pragma ComponentBehavior: Bound
import QtQuick
import "glassgeometry.js" as Geometry

// The single glass material: `variant` picks a row of Materials.table, so profiles never duplicate.
// `floating` surfaces (toolbars) also refract Theme.contentLayer or an explicit `contentLayer`; with a
// `partner` item the two shapes melt together when close, like Apple's glass containers.
// `refractContent` lets a panel outside the captured content (menus, popovers, sibling panels) refract
// it: the shared content layer grows to cover the panel instead of adding a capture of its own.
// `adaptiveLabels` measures what the glass shows and exposes `labelColor`, light or dark for contrast.
Item {
    id: root

    property string variant: "surface"   // a key of Materials.table
    property real radius: Metrics.radiusMd
    property color tint: Colors.glassTint; Behavior on tint { ColorAnimation { duration: Metrics.durationNormal } }
    property real tintStrength: -1; Behavior on tintStrength { NumberAnimation { duration: Metrics.durationNormal } }
    property real lightBoost: 0; Behavior on lightBoost { NumberAnimation { duration: Metrics.durationFast } }
    property bool shadowEnabled: true
    property bool floating: false
    property bool refractContent: false
    property GlassBackdrop contentLayer: floating || refractContent ? Theme.contentLayer : null
    property bool adaptiveLabels: false
    readonly property LuminanceProbe probeItem: probe.item as LuminanceProbe
    readonly property real backdropLuminance: probeItem ? probeItem.luminance : -1
    readonly property bool darkLabels: probeItem && probeItem.luminance >= 0 ? probeItem.darkLabels : !Theme.dark
    readonly property color labelColor: !adaptiveLabels ? Colors.text : darkLabels ? Colors.labelOnLight : Colors.labelOnDark
    property bool pointerLight: false   // a soft light follows the pointer while hovering
    property Item partner: null         // second shape of a liquid merge (a plain Item)
    property real partnerRadius: partner ? Math.min(partner.width, partner.height) / 2 : 0
    property real blend: 28             // how far apart the shapes start to melt, in px

    // tintStrength -1 keeps the profile; any profile value is graded per surface: ({ refraction: 40 }).
    property var overrides: ({})
    readonly property var profile: Object.assign(Materials.profile(variant), overrides)
    readonly property real margin: shadowEnabled ? profile.shadowBlur + profile.shadowOffset : 0
    readonly property GlassBackdrop ambient: Theme.backdrop
    readonly property bool shaderPath: Theme.gpuEffects && ambient !== null
    property rect box: Qt.rect(0, 0, width, height)   // glass plus partner, own coordinates
    property GlassBackdrop demandedFrom: null
    function updateSourceRect() {
        if (!fx.visible)
            return
        box = Geometry.unionBox(root, partner, box)
        fx.partner = Geometry.partnerShape(root, partner, fx.partner)
        fx.sourceRect = Geometry.regionIn(fx, ambient, fx.sourceRect)
        syncDemand()
        if (contentLayer)
            fx.layerRect = Geometry.regionIn(fx, contentLayer, fx.layerRect)
    }
    // A surface inside the captured source would sample itself, so it never asks for coverage.
    function syncDemand() {
        const layer = refractContent && fx.visible && contentLayer
                      && !Geometry.within(root, contentLayer.source) ? contentLayer : null
        if (demandedFrom && demandedFrom !== layer)
            demandedFrom.release(root)
        demandedFrom = layer
        if (layer)
            layer.demand(root, fx.mapToItem(layer.source, 0, 0, fx.width, fx.height))
    }
    onRefractContentChanged: syncDemand()
    onContentLayerChanged: syncDemand()
    Component.onDestruction: if (demandedFrom) demandedFrom.release(root)

    ShaderEffect {
        id: fx
        visible: root.shaderPath && root.width > 0 && root.height > 0
        x: root.box.x - root.margin
        y: root.box.y - root.margin
        width: root.box.width + 2 * root.margin
        height: root.box.height + 2 * root.margin

        readonly property GlassBackdrop over: root.contentLayer ?? root.ambient
        property Item ambientBlur: root.ambient ? root.ambient.texture : null
        property Item ambientSharp: root.ambient ? root.ambient.sharp : null
        property Item layerBlur: over ? over.texture : null
        property Item layerSharp: over ? over.sharp : null
        property rect sourceRect
        property rect layerRect
        property real layerMix: root.contentLayer && root.contentLayer.active ? 1 : 0
        property vector4d tint: Qt.vector4d(root.tint.r, root.tint.g, root.tint.b,
                                            root.tintStrength >= 0 ? root.tintStrength : root.profile.tint)
        property vector4d rimColor: Qt.vector4d(1, 1, 1, Math.min(1, root.profile.rim + root.lightBoost))
        property size itemSize: Qt.size(width, height)
        property point shapeCenter: Qt.point(root.width / 2 - root.box.x - root.box.width / 2,
                                             root.height / 2 - root.box.y - root.box.height / 2)
        property size shapeHalf: Qt.size(root.width / 2, root.height / 2)
        property vector4d partner
        property real partnerRadius: root.partnerRadius
        property real blend: root.partner ? root.blend : 0
        property point lightDir: Materials.lightDirection
        property real radius: root.radius
        property real borderWidth: Metrics.border
        property real highlight: root.profile.highlight + root.lightBoost * 0.5
        property real refraction: root.profile.refraction
        property real bevel: root.profile.bevel
        property real magnify: root.profile.magnify
        property real dispersion: root.profile.dispersion
        property real frost: root.profile.frost
        property real saturation: root.profile.saturation
        property real dim: root.profile.dim
        property real edgeFade: root.profile.edgeFade
        property point pointer: Qt.point(hover.point.position.x - root.width / 2, hover.point.position.y - root.height / 2)
        property real pointerGlow: hover.hovered ? 0.12 : 0
        Behavior on pointerGlow { NumberAnimation { duration: Metrics.durationNormal } }
        property real shadowOpacity: root.shadowEnabled ? root.profile.shadow : 0
        property real shadowBlur: Math.max(1, root.profile.shadowBlur)
        property real shadowOffset: root.profile.shadowOffset
        property real backdropMix: root.ambient && root.ambient.active ? 1 : 0
        property real fillOpacity: root.tintStrength >= 0 ? Math.max(root.tintStrength, root.profile.fill)
                                                          : root.profile.fill

        fragmentShader: Qt.resolvedUrl("../shaders/glass.frag.qsb")
        onVisibleChanged: { root.syncDemand(); root.updateSourceRect() }
    }

    HoverHandler { id: hover; enabled: root.pointerLight && fx.visible }
    Loader { id: probe; active: root.adaptiveLabels && fx.visible; sourceComponent: LuminanceProbe { target: fx } }

    // Own and ancestor moves (layout, scrolling, popups, dragging) all render a frame: track once per frame.
    Connections {
        target: fx.visible ? root.Window.window : null
        function onAfterAnimating() {
            root.updateSourceRect()
            if (root.probeItem)
                root.probeItem.schedule()
        }
    }
    Connections { target: Theme; function onSyncRequested() { root.updateSourceRect() } }
    GlassFallback { anchors.fill: parent; material: root; visible: !root.shaderPath }
}
