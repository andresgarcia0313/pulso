pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic

// Segmented tab bar on navigation glass. One elevated pill slides under the current tab;
// the active label also turns bold and accent, so selection reads without the pill.
TabBar {
    id: control

    property list<string> labels
    property real radius: Metrics.radiusSm
    property GlassBackdrop backdropLayer: null   // set when the bar floats over scrolling content
    padding: 3
    implicitHeight: Metrics.controlHeight
    spacing: 2

    Repeater {
        model: control.labels
        delegate: TabButton {
            id: tab
            required property string modelData
            text: modelData
            hoverEnabled: true
            implicitHeight: control.availableHeight
            font.pixelSize: Metrics.fontBody
            font.weight: checked ? Font.DemiBold : Font.Medium
            Accessible.name: text
            contentItem: Text {
                text: tab.text
                font: tab.font
                color: !tab.enabled ? Colors.textDisabled : tab.checked ? Colors.accentText : Colors.text
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                opacity: tab.hovered || tab.checked ? 1 : 0.85
            }
            background: FocusRing { target: tab; radius0: control.radius - 3 }
        }
    }

    background: GlassMaterial {
        variant: "navigation"
        radius: control.radius
        contentLayer: control.backdropLayer

        GlassMaterial {
            visible: control.currentItem !== null
            variant: "elevated"
            shadowEnabled: false
            contentLayer: control.backdropLayer
            radius: control.radius - 3
            tintStrength: 0.85
            x: control.currentItem ? control.currentItem.x + control.leftPadding : 0
            y: control.topPadding
            width: control.currentItem ? control.currentItem.width : 0
            height: control.availableHeight
            Behavior on x { NumberAnimation { duration: Metrics.durationNormal; easing.type: Metrics.easing } }
            Behavior on width { NumberAnimation { duration: Metrics.durationNormal; easing.type: Metrics.easing } }
        }
    }
}
