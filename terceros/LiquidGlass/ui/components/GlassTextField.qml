import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// Labeled text field. `search` adds a magnifier and a clear button; `errorText` marks the
// field invalid with text and an icon, not only a red border.
ColumnLayout {
    id: root

    property string label
    property string errorText
    property bool search: false
    property bool floating: false
    property alias text: field.text
    property alias placeholderText: field.placeholderText
    property alias validator: field.validator
    property alias acceptableInput: field.acceptableInput
    property alias field: field

    signal accepted()

    spacing: Metrics.spacingXs

    Text {
        visible: root.label !== ""
        text: root.label
        color: root.enabled ? Colors.textSecondary : Colors.textDisabled
        font.pixelSize: Metrics.fontCaption
        font.weight: Font.Medium
    }

    TextField {
        id: field
        Layout.fillWidth: true
        implicitHeight: Metrics.controlHeight
        leftPadding: root.search ? Metrics.spacingMd + Metrics.iconSm + Metrics.spacingSm : Metrics.spacingMd
        rightPadding: clear.visible ? Metrics.controlHeight : Metrics.spacingMd
        color: Colors.text
        placeholderTextColor: Colors.textSecondary
        selectionColor: Colors.accentFill
        selectedTextColor: Colors.onFill
        font.pixelSize: Metrics.fontBody
        hoverEnabled: true
        Accessible.name: root.label !== "" ? root.label : placeholderText
        Accessible.description: root.errorText
        onAccepted: root.accepted()
        Keys.onEscapePressed: event => { if (root.search && field.text !== "") { field.clear(); event.accepted = true } else event.accepted = false }

        background: GlassMaterial {
            variant: "interactive"
            floating: root.floating
            radius: root.floating ? height / 2 : Metrics.radiusSm
            shadowEnabled: false
            tintStrength: field.activeFocus ? 0.78 : 0.6
            lightBoost: field.hovered ? 0.08 : 0
            opacity: root.enabled ? 1 : 0.55
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: "transparent"
                border.width: field.activeFocus || root.errorText !== "" ? Metrics.focusWidth : 0
                border.color: root.errorText !== "" ? Colors.dangerText : Colors.focus
            }
        }

        GlassIcon {
            visible: root.search
            name: "search"
            size: Metrics.iconSm
            color: Colors.textSecondary
            x: Metrics.spacingMd
            anchors.verticalCenter: parent.verticalCenter
        }
        GlassIconButton {
            id: clear
            visible: root.search && field.text !== ""
            kind: "neutral"
            iconName: "close"
            text: qsTr("Limpiar búsqueda")
            focusPolicy: Qt.NoFocus
            implicitHeight: Metrics.controlHeightSm
            implicitWidth: Metrics.controlHeightSm
            anchors.right: parent.right
            anchors.rightMargin: Metrics.spacingXs
            anchors.verticalCenter: parent.verticalCenter
            onClicked: field.clear()
        }
    }

    Row {
        visible: root.errorText !== ""
        spacing: Metrics.spacingXs
        GlassIcon { name: "info"; size: Metrics.iconSm; color: Colors.dangerText }
        Text { text: root.errorText; color: Colors.dangerText; font.pixelSize: Metrics.fontCaption }
    }
}
