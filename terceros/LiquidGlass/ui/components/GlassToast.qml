import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// Transient notification at the top right. Announced to assistive tech, closes itself after
// `duration` ms (paused while hovered) or with its close button.
GlassPopup {
    id: control

    property string title
    property string message
    property string iconName: "bell"
    property int duration: 4000

    function show(newTitle, newMessage) {
        title = newTitle
        message = newMessage
        open()
        hideTimer.restart()   // a new message always gets its full time
    }

    x: parent ? parent.width - width - Metrics.spacingXl : 0
    y: Metrics.spacingXl + 56
    width: 320
    padding: Metrics.spacingMd
    closePolicy: Popup.CloseOnEscape
    focus: false

    Timer {
        id: hideTimer
        running: control.opened && !hover.hovered
        interval: control.duration
        onTriggered: control.close()
    }

    contentItem: RowLayout {
        spacing: Metrics.spacingMd
        HoverHandler { id: hover }
        Accessible.role: Accessible.AlertMessage
        Accessible.name: control.title
        Accessible.description: control.message
        GlassIcon { Layout.alignment: Qt.AlignTop; name: control.iconName; color: Colors.accentText }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Text { Layout.fillWidth: true; text: control.title; color: Colors.text; font.pixelSize: Metrics.fontBody; font.weight: Font.DemiBold; wrapMode: Text.Wrap }
            Text { Layout.fillWidth: true; text: control.message; color: Colors.textSecondary; font.pixelSize: Metrics.fontCaption; wrapMode: Text.Wrap }
        }
        GlassIconButton {
            Layout.alignment: Qt.AlignTop
            implicitWidth: Metrics.controlHeightSm
            implicitHeight: Metrics.controlHeightSm
            kind: "neutral"
            iconName: "close"
            text: qsTr("Cerrar aviso")
            onClicked: control.close()
        }
    }
}
