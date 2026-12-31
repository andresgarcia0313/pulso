import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// Container on the surface material with optional title and subtitle.
// When `clickable`, taps reach the card only if no inner control took them.
Pane {
    id: control

    property string title
    property string subtitle
    property string variant: "content"   // cards live in the content layer: standard material, no lens
    property bool clickable: false
    default property alias content: body.data

    signal clicked()

    padding: Metrics.spacingLg
    hoverEnabled: clickable
    activeFocusOnTab: clickable
    Accessible.role: clickable ? Accessible.Button : Accessible.Grouping
    Accessible.name: title
    Keys.onSpacePressed: if (clickable) clicked()
    Keys.onReturnPressed: if (clickable) clicked()

    contentItem: ColumnLayout {
        spacing: Metrics.spacingSm
        Text {
            Layout.fillWidth: true
            visible: control.title !== ""
            text: control.title
            color: Colors.text
            font.pixelSize: Metrics.fontTitle
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
        Text {
            Layout.fillWidth: true
            visible: control.subtitle !== ""
            text: control.subtitle
            color: Colors.textSecondary
            font.pixelSize: Metrics.fontBody
            wrapMode: Text.Wrap
        }
        ColumnLayout {
            id: body
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Metrics.spacingSm
        }
    }

    background: GlassMaterial {
        variant: control.variant
        radius: Metrics.radiusLg
        lightBoost: control.clickable && control.hovered ? 0.10 : 0

        TapHandler {
            enabled: control.clickable
            onTapped: control.clicked()
        }
        FocusRing { target: control; radius0: Metrics.radiusLg; visible: control.clickable && control.visualFocus }
    }
}
