pragma Singleton
import QtQuick

// Material profiles. Every variant is one row of the same table, rendered by the same shader.
// Glass belongs to the functional layer (bars, controls, popovers); `content` and `background`
// are the standard materials of the content layer, without lens. `thick` is the deep lens of
// control-center buttons and widgets; `media` is clear glass dimmed over bright media.
QtObject {
    readonly property point lightDirection: Qt.point(-0.45, -0.89) // upper left, shared by all surfaces

    // tint: strength over the backdrop · frost: 0 clear, 1 blurred · sat: vibrancy of what shows through
    // refraction/bevel/magnify/dispersion: lens · rim/highlight: light · shadow*: elevation · fill: flat fallback alpha
    readonly property var table: ({
        background:  { tint: 0.40, frost: 1.00, sat: 1.15, refraction: 0,  bevel: 12, magnify: 0,    dispersion: 0,    rim: 0.16, highlight: 0.03, shadow: 0.00, shadowBlur: 0,  shadowOffset: 0,  fill: 0.55 },
        content:     { tint: 0.72, frost: 1.00, sat: 1.20, refraction: 0,  bevel: 12, magnify: 0,    dispersion: 0,    rim: 0.12, highlight: 0.02, shadow: 0.08, shadowBlur: 12, shadowOffset: 3,  fill: 0.86 },
        surface:     { tint: 0.50, frost: 0.92, sat: 1.30, refraction: 10, bevel: 18, magnify: 0,    dispersion: 0.3,  rim: 0.30, highlight: 0.07, shadow: 0.16, shadowBlur: 18, shadowOffset: 6,  fill: 0.74 },
        interactive: { tint: 0.42, frost: 0.80, sat: 1.35, refraction: 8,  bevel: 12, magnify: 0,    dispersion: 0.4,  rim: 0.38, highlight: 0.10, shadow: 0.12, shadowBlur: 10, shadowOffset: 3,  fill: 0.68 },
        navigation:  { tint: 0.38, frost: 0.90, sat: 1.40, refraction: 16, bevel: 22, magnify: 0.02, dispersion: 0.5,  rim: 0.40, highlight: 0.09, shadow: 0.16, shadowBlur: 18, shadowOffset: 5,  fill: 0.78 },
        elevated:    { tint: 0.62, frost: 0.75, sat: 1.35, refraction: 12, bevel: 18, magnify: 0,    dispersion: 0.4,  rim: 0.40, highlight: 0.10, shadow: 0.26, shadowBlur: 28, shadowOffset: 10, fill: 0.86 },
        modal:       { tint: 0.78, frost: 0.95, sat: 1.25, refraction: 8,  bevel: 18, magnify: 0,    dispersion: 0.2,  rim: 0.40, highlight: 0.08, shadow: 0.34, shadowBlur: 40, shadowOffset: 14, fill: 0.93 },
        clear:       { tint: 0.04, frost: 0.00, sat: 1.25, refraction: 34, bevel: 34, magnify: 0.10, dispersion: 0.50, rim: 0.46, highlight: 0.14, shadow: 0.18, shadowBlur: 24, shadowOffset: 8,  fill: 0.40 },
        thick:       { tint: 0.06, frost: 0.80, sat: 1.70, refraction: 34, bevel: 42, magnify: 0.22, dispersion: 0.45, rim: 0.58, highlight: 0.16, shadow: 0.20, shadowBlur: 22, shadowOffset: 8,  fill: 0.55 },
        media:       { tint: 0.02, frost: 0.10, sat: 1.15, refraction: 14, bevel: 18, magnify: 0,    dispersion: 0.30, rim: 0.34, highlight: 0.06, shadow: 0.10, shadowBlur: 16, shadowOffset: 6,  fill: 0.45, dim: 0.35 },
        scrollEdge:  { tint: 0.45, frost: 1.00, sat: 1.20, refraction: 0,  bevel: 1,  magnify: 0,    dispersion: 0,    rim: 0.00, highlight: 0.00, shadow: 0.00, shadowBlur: 0,  shadowOffset: 0,  fill: 0.70 }
    })

    // Per quality level: blur radius, texture resolutions and lens strength; "performance" reads no textures.
    readonly property real blurMax: (Theme.quality === "high" ? 64 : 40) * Theme.blurStrength
    readonly property real backdropScale: Theme.quality === "high" ? 0.5 : 0.25
    readonly property real sharpScale: Theme.quality === "high" ? 1 : 0.5
    readonly property bool backdropBlur: Theme.gpuEffects && Theme.quality !== "performance"
    readonly property real refractionScale: Theme.quality === "high" ? 1 : Theme.quality === "balanced" ? 0.6 : 0
    readonly property real dispersionScale: Theme.quality === "high" ? 1 : 0

    // Theme.transparency works like the macOS 27 slider: 0 ultraclear, 0.5 default, 1 fully tinted.
    readonly property real tintScale: 0.5 + Theme.transparency
    readonly property real frostScale: 0.6 + 0.8 * Theme.transparency

    function profile(variant) {
        const base = table[variant] ?? table.surface
        const hc = Theme.highContrast
        const opaque = Theme.reduceTransparency
        const lens = opaque ? 0 : refractionScale * Theme.lensStrength
        return {
            tint: opaque ? 0.96 : Math.min(0.95, base.tint * tintScale + (hc ? 0.25 : 0) + (Theme.dark ? 0.08 : 0)),
            frost: opaque || hc ? 1 : Math.min(1, base.frost * frostScale),
            saturation: base.sat,
            dim: opaque ? 0 : (base.dim ?? 0),
            rim: Math.min(0.75, base.rim * (hc ? 1.8 : 1) * (Theme.dark ? 0.7 : 1)),
            highlight: base.highlight * (hc ? 0.5 : 1),
            refraction: base.refraction * lens,
            bevel: base.bevel,
            magnify: base.magnify * lens,
            dispersion: opaque ? 0 : base.dispersion * dispersionScale * Math.min(1, Theme.lensStrength),
            shadow: Math.min(0.6, base.shadow * (Theme.dark ? 1.9 : 1)),
            shadowBlur: base.shadowBlur,
            shadowOffset: base.shadowOffset,
            fill: opaque ? 0.97 : Math.min(0.97, base.fill * (0.7 + 0.6 * Theme.transparency) + (hc ? 0.15 : 0)),
            edgeFade: variant === "scrollEdge" ? 1 : 0
        }
    }
}
