import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// Modal dialog on the modal material with a dimmed backdrop. Esc rejects; Enter activates the
// focused button. Focus starts on Cancel when the action is destructive, on Accept otherwise.
Dialog {
    id: control

    property string message
    property string acceptText: qsTr("Aceptar")
    property string rejectText: qsTr("Cancelar")
    property bool destructive: false

    anchors.centerIn: Overlay.overlay
    width: Math.min(440, (parent ? parent.width : 440) - 2 * Metrics.spacingXl)
    modal: true
    focus: true
    padding: Metrics.spacingXl
    topPadding: Metrics.spacingXl

    header: Text {
        leftPadding: Metrics.spacingXl
        rightPadding: Metrics.spacingXl
        topPadding: Metrics.spacingXl
        text: control.title
        color: Colors.text
        font.pixelSize: Metrics.fontTitle + 2
        font.weight: Font.DemiBold
        wrapMode: Text.Wrap
    }

    contentItem: Text {
        text: control.message
        color: Colors.textSecondary
        font.pixelSize: Metrics.fontBody
        wrapMode: Text.Wrap
    }

    footer: RowLayout {
        spacing: Metrics.spacingSm
        Item { Layout.fillWidth: true; Layout.leftMargin: Metrics.spacingXl }
        GlassButton {
            id: rejectButton
            text: control.rejectText
            kind: "secondary"
            Layout.bottomMargin: Metrics.spacingXl
            onClicked: control.reject()
            Keys.onReturnPressed: clicked()
            Keys.onEnterPressed: clicked()
        }
        GlassButton {
            id: acceptButton
            text: control.acceptText
            kind: control.destructive ? "destructive" : "primary"
            Layout.bottomMargin: Metrics.spacingXl
            Layout.rightMargin: Metrics.spacingXl
            onClicked: control.accept()
            Keys.onReturnPressed: clicked()
            Keys.onEnterPressed: clicked()
        }
    }

    onOpened: (destructive ? rejectButton : acceptButton).forceActiveFocus()

    background: GlassMaterial { variant: "modal"; radius: Metrics.radiusXl; refractContent: true }

    Overlay.modal: Rectangle {
        color: Colors.scrim
        Behavior on opacity { NumberAnimation { duration: Metrics.durationNormal } }
    }

    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Metrics.durationSlow; easing.type: Metrics.easing }
        NumberAnimation { property: "scale"; from: 0.94; to: 1; duration: Metrics.durationSlow; easing.type: Metrics.easing }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Metrics.durationNormal }
    }
}
