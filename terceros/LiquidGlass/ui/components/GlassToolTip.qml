import QtQuick
import QtQuick.Controls.Basic

// Tooltip on elevated glass; controls declare it as a child and bind `visible` to hover.
ToolTip {
    id: control

    delay: 500
    timeout: 6000
    padding: Metrics.spacingSm
    font.pixelSize: Metrics.fontCaption

    contentItem: Text {
        text: control.text
        font: control.font
        color: Colors.text
        wrapMode: Text.Wrap
    }

    background: GlassMaterial {
        variant: "elevated"
        radius: Metrics.radiusXs
    }

    enter: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Metrics.durationFast } }
    exit: Transition { NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Metrics.durationFast } }
}
