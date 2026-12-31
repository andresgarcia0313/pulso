import QtQuick
import QtQuick.Controls.Basic

// Switch whose track turns into accent glass when on; the knob position carries the state.
Switch {
    id: control

    hoverEnabled: true
    spacing: Metrics.spacingMd
    font.pixelSize: Metrics.fontBody
    Accessible.name: text

    indicator: Item {
        implicitWidth: 46
        implicitHeight: 28
        x: control.leftPadding
        y: (control.height - height) / 2
        opacity: control.enabled ? 1 : 0.5

        GlassMaterial {
            anchors.fill: parent
            variant: "interactive"
            radius: height / 2
            shadowEnabled: false
            tint: control.checked ? Colors.accentFill : Colors.glassTint
            tintStrength: control.checked ? 0.9 : 0.45
            lightBoost: control.hovered ? 0.1 : 0
        }
        Knob {
            x: control.checked ? parent.width - width - 3 : 3
            anchors.verticalCenter: parent.verticalCenter
            pressed: control.pressed
            Behavior on x { NumberAnimation { duration: Metrics.durationNormal; easing.type: Metrics.easing } }
        }
        FocusRing { target: control; radius0: height / 2 }
    }

    contentItem: Text {
        leftPadding: control.indicator.width + control.spacing
        text: control.text
        font: control.font
        color: control.enabled ? Colors.text : Colors.textDisabled
        verticalAlignment: Text.AlignVCenter
    }
}
