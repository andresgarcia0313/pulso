import QtQuick

// Keyboard focus indicator drawn outside the control so it never shifts the layout.
Rectangle {
    property var target: parent   // a Control (visualFocus) or any focusable Item
    property real radius0: Metrics.radiusSm

    anchors.fill: parent
    anchors.margins: -3
    radius: radius0 + 3
    color: "transparent"
    border.width: Metrics.focusWidth
    border.color: Colors.focus
    visible: target && (target.visualFocus ?? target.activeFocus)
    Accessible.ignored: true
}
