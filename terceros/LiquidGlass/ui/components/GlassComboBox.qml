pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic

// Drop-down selector: interactive glass field, elevated glass list, full keyboard support from ComboBox.
ComboBox {
    id: control

    property string label
    hoverEnabled: true
    implicitHeight: Metrics.controlHeight
    font.pixelSize: Metrics.fontBody
    leftPadding: Metrics.spacingMd
    Accessible.name: label

    contentItem: Text {
        text: control.displayText
        font: control.font
        color: control.enabled ? Colors.text : Colors.textDisabled
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    indicator: GlassIcon {
        x: control.width - width - Metrics.spacingMd
        y: (control.height - height) / 2
        name: "chevronDown"
        size: Metrics.iconSm
        color: Colors.textSecondary
        rotation: control.popup.visible ? 180 : 0
        Behavior on rotation { NumberAnimation { duration: Metrics.durationNormal } }
    }

    background: GlassMaterial {
        implicitWidth: 180
        variant: "interactive"
        radius: Metrics.radiusSm
        lightBoost: control.hovered ? 0.12 : 0
        opacity: control.enabled ? 1 : 0.55
        FocusRing { target: control; radius0: Metrics.radiusSm }
    }

    delegate: GlassMenuItem {
        required property var modelData
        required property int index
        width: ListView.view.width
        text: control.textRole ? modelData[control.textRole] : modelData
        highlighted: control.highlightedIndex === index
        font.weight: control.currentIndex === index ? Font.DemiBold : Font.Normal
    }

    popup: GlassPopup {
        y: control.height + Metrics.spacingXs
        width: control.width
        padding: Metrics.spacingXs
        contentItem: ListView {
            clip: true
            implicitHeight: Math.min(contentHeight, 280)
            model: control.delegateModel
            currentIndex: control.highlightedIndex
            ScrollBar.vertical: GlassScrollBar {}
        }
    }
}
