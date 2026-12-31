import QtQuick
import QtQuick.Controls.Basic

// Floating panel on elevated glass with a short fade and lift; base for menus, toasts and lists.
Popup {
    id: control

    property string variant: "elevated"
    property real radius: Metrics.radiusMd
    property bool refractContent: true   // refracts the app content beneath, see GlassMaterial

    padding: Metrics.spacingSm
    margins: Metrics.spacingSm

    background: GlassMaterial {
        variant: control.variant
        radius: control.radius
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
