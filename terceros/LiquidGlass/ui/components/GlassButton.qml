import QtQuick
import QtQuick.Controls.Basic

// Push button on the interactive glass. kind: primary | secondary | neutral | destructive.
// Checkable buttons show selection with accent glass plus weight, never by color alone.
Button {
    id: control

    property string kind: "secondary"
    property string iconName: ""
    property bool iconOnly: false
    property bool floating: false   // set when the button sits in a GlassToolbar

    readonly property bool filled: kind === "primary" || kind === "destructive"
    readonly property color labelColor: !enabled ? Colors.textDisabled
                                        : filled ? Colors.onFill
                                        : kind === "destructive" ? Colors.dangerText
                                        : checked ? Colors.accentText : Colors.text

    implicitWidth: Math.max(implicitBackgroundWidth, implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Metrics.controlHeight
    padding: iconOnly ? 0 : Metrics.spacingLg
    topPadding: 0
    bottomPadding: 0
    hoverEnabled: true
    font.pixelSize: Metrics.fontBody
    font.weight: checked || filled ? Font.DemiBold : Font.Medium
    Accessible.name: text

    // Springy press, as on macOS 27; it scales the drawing only, never the layout.
    scale: down ? 0.96 : 1
    Behavior on scale {
        enabled: !Theme.reducedMotion
        SpringAnimation { spring: 5; damping: 0.3; epsilon: 0.002 }
    }

    GlassToolTip {
        text: control.text
        visible: control.iconOnly && control.hovered && control.text !== ""
    }

    contentItem: Row {
        spacing: Metrics.spacingSm
        GlassIcon {
            anchors.verticalCenter: parent.verticalCenter
            visible: control.iconName !== ""
            name: control.iconName
            color: control.labelColor
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: !control.iconOnly && control.text !== ""
            text: control.text
            font: control.font
            color: control.labelColor
        }
    }

    background: Item {
        implicitWidth: control.iconOnly ? Metrics.controlHeight : 88
        implicitHeight: Metrics.controlHeight
        opacity: control.enabled ? 1 : 0.55

        GlassMaterial {
            anchors.fill: parent
            visible: control.kind !== "neutral" || control.hovered || control.down || control.checked
            variant: "interactive"
            floating: control.floating
            pointerLight: true
            radius: control.iconOnly ? height / 2 : Metrics.radiusSm
            shadowEnabled: control.kind !== "neutral"
            tint: control.kind === "destructive" ? Colors.dangerFill
                  : control.filled || control.checked ? Colors.accentFill : Colors.glassTint
            tintStrength: control.filled ? (control.down ? 1 : 0.9)
                          : control.checked ? 0.32
                          : control.down ? 0.68 : Materials.profile("interactive").tint
            lightBoost: control.hovered && control.enabled ? 0.14 : 0
        }

        FocusRing {
            target: control
            radius0: control.iconOnly ? height / 2 : Metrics.radiusSm
        }
    }
}
