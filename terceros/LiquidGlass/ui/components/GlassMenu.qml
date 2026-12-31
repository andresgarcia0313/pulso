import QtQuick
import QtQuick.Controls.Basic

// Context or overflow menu on elevated glass. Items are GlassMenuItem; arrows, Enter and Esc come from Menu.
// Like macOS 27 menus, it refracts the app content beneath it, not only the wallpaper.
Menu {
    id: control

    property bool refractContent: true

    padding: Metrics.spacingXs
    margins: Metrics.spacingSm
    delegate: GlassMenuItem {}

    background: GlassMaterial {
        implicitWidth: 220
        variant: "elevated"
        radius: Metrics.radiusMd
        refractContent: control.refractContent
    }

    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Metrics.durationNormal; easing.type: Metrics.easing }
        NumberAnimation { property: "scale"; from: 0.96; to: 1; duration: Metrics.durationNormal; easing.type: Metrics.easing }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Metrics.durationFast }
    }
}
