import QtQuick
import QtQuick.Controls.Basic

// Radio button: accent ring with an inner dot when selected; exclusivity comes from RadioButton.
RadioButton {
    id: control

    hoverEnabled: true
    spacing: Metrics.spacingSm
    font.pixelSize: Metrics.fontBody
    Accessible.name: text

    indicator: Item {
        implicitWidth: 22
        implicitHeight: 22
        x: control.leftPadding
        y: (control.height - height) / 2
        opacity: control.enabled ? 1 : 0.5

        GlassMaterial {
            anchors.fill: parent
            variant: "interactive"
            radius: width / 2
            shadowEnabled: false
            tint: control.checked ? Colors.accentFill : Colors.glassTint
            tintStrength: control.checked ? 0.92 : 0.5
            lightBoost: control.hovered ? 0.12 : 0
        }
        Rectangle {
            anchors.centerIn: parent
            width: 8; height: 8; radius: 4
            visible: control.checked
            color: Colors.onFill
        }
        FocusRing { target: control; radius0: width / 2 }
    }

    contentItem: Text {
        leftPadding: control.indicator.width + control.spacing
        text: control.text
        font: control.font
        color: control.enabled ? Colors.text : Colors.textDisabled
        verticalAlignment: Text.AlignVCenter
    }
}
