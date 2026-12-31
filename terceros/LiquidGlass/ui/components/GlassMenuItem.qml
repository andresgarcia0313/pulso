import QtQuick
import QtQuick.Controls.Basic

// Menu row: highlight follows keyboard and pointer; `destructive` uses the danger text color.
MenuItem {
    id: control

    property bool destructive: false

    implicitHeight: Metrics.controlHeightSm + 4
    padding: Metrics.spacingMd
    font.pixelSize: Metrics.fontBody

    contentItem: Text {
        text: control.text
        font: control.font
        color: !control.enabled ? Colors.textDisabled : control.destructive ? Colors.dangerText : Colors.text
        verticalAlignment: Text.AlignVCenter
    }

    background: Rectangle {
        radius: Metrics.radiusXs
        color: control.highlighted ? Qt.rgba(Colors.accentFill.r, Colors.accentFill.g, Colors.accentFill.b, 0.22)
                                   : "transparent"
        Behavior on color { ColorAnimation { duration: Metrics.durationFast } }
    }
}
