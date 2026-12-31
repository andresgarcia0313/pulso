import QtQuick
import QtQuick.Controls.Basic

// Thin overlay scroll bar that widens on hover and fades when idle.
ScrollBar {
    id: control

    hoverEnabled: true
    padding: 2
    minimumSize: 0.08

    contentItem: Rectangle {
        implicitWidth: control.hovered || control.pressed ? 8 : 4
        implicitHeight: implicitWidth
        radius: width / 2
        color: Qt.rgba(Colors.text.r, Colors.text.g, Colors.text.b, control.pressed ? 0.55 : 0.32)
        opacity: control.policy === ScrollBar.AlwaysOn || control.active || control.hovered ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Metrics.durationSlow } }
        Behavior on implicitWidth { NumberAnimation { duration: Metrics.durationFast } }
    }
}
