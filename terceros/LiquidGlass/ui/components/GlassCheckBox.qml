import QtQuick
import QtQuick.Controls.Basic

// Check box: accent glass with a check mark when on, so state never depends on color alone.
CheckBox {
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
            radius: 6
            shadowEnabled: false
            tint: control.checked ? Colors.accentFill : Colors.glassTint
            tintStrength: control.checked ? 0.92 : 0.5
            lightBoost: control.hovered ? 0.12 : 0
        }
        GlassIcon {
            anchors.centerIn: parent
            visible: control.checkState === Qt.Checked
            name: "check"
            size: 16
            color: Colors.onFill
        }
        Rectangle {
            anchors.centerIn: parent
            visible: control.checkState === Qt.PartiallyChecked
            width: 10; height: 2; radius: 1
            color: Colors.onFill
        }
        FocusRing { target: control; radius0: 6 }
    }

    contentItem: Text {
        leftPadding: control.indicator.width + control.spacing
        text: control.text
        font: control.font
        color: control.enabled ? Colors.text : Colors.textDisabled
        verticalAlignment: Text.AlignVCenter
    }
}
