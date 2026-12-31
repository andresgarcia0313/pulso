import QtQuick
import QtQuick.Controls.Basic

// Horizontal slider: glass groove, accent fill bound to the real value, keyboard steps from Slider.
Slider {
    id: control

    property string label
    hoverEnabled: true
    implicitHeight: Metrics.controlHeight
    Accessible.name: label

    background: Item {
        x: control.leftPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        implicitWidth: 200
        implicitHeight: 6
        width: control.availableWidth
        height: implicitHeight
        opacity: control.enabled ? 1 : 0.5

        GlassMaterial {
            anchors.fill: parent
            variant: "interactive"
            radius: height / 2
            shadowEnabled: false
            tintStrength: 0.5
        }
        Rectangle {
            width: control.visualPosition * parent.width
            height: parent.height
            radius: height / 2
            color: Colors.accentFill
        }
    }

    handle: Knob {
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: control.topPadding + (control.availableHeight - height) / 2
        pressed: control.pressed
        opacity: control.enabled ? 1 : 0.6
        FocusRing { target: control; radius0: width / 2 }
    }
}
