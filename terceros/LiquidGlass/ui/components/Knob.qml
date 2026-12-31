import QtQuick
import QtQuick.Effects

// Bright handle shared by switch and slider. RectangularShadow is analytic: no extra texture pass.
Rectangle {
    property bool pressed: false

    implicitWidth: 22
    implicitHeight: 22
    radius: width / 2
    color: "#FFFFFF"
    border.width: Theme.highContrast ? 1.5 : 0.5
    border.color: Qt.rgba(0, 0, 0, Theme.highContrast ? 0.6 : 0.12)
    scale: pressed ? 1.08 : 1
    Behavior on scale { NumberAnimation { duration: Metrics.durationFast; easing.type: Metrics.easing } }

    RectangularShadow {
        z: -1
        anchors.fill: parent
        radius: parent.radius
        offset.y: 1.5
        blur: 6
        color: Qt.rgba(0, 0, 0, Theme.dark ? 0.5 : 0.22)
    }
}
