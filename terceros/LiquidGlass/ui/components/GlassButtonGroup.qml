pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic

// Capsule of related icon actions with hairline separators, as in macOS toolbars.
// `actions`: [{ icon, text, enabled? }]; `text` is the accessible name and tooltip.
Item {
    id: root

    property list<var> actions
    signal activated(int index)

    implicitWidth: row.implicitWidth + 8
    implicitHeight: Metrics.controlHeight
    Accessible.role: Accessible.ToolBar

    GlassMaterial {
        anchors.fill: parent
        variant: "interactive"
        floating: true
        radius: height / 2
    }

    Row {
        id: row
        anchors.centerIn: parent
        Repeater {
            model: root.actions
            delegate: Row {
                id: slot
                required property var modelData
                required property int index
                Rectangle {
                    visible: slot.index > 0
                    width: 1
                    height: root.height * 0.45
                    anchors.verticalCenter: parent.verticalCenter
                    color: Colors.separator
                }
                Button {
                    id: action
                    implicitWidth: Metrics.controlHeight + 4
                    implicitHeight: root.height - 6
                    enabled: slot.modelData.enabled ?? true
                    hoverEnabled: true
                    Accessible.name: slot.modelData.text
                    onClicked: root.activated(slot.index)
                    contentItem: GlassIcon {
                        name: slot.modelData.icon
                        color: action.enabled ? Colors.text : Colors.textDisabled
                    }
                    background: Rectangle {
                        radius: height / 2
                        color: action.down ? Colors.track : action.hovered ? Qt.rgba(Colors.text.r, Colors.text.g, Colors.text.b, 0.06) : "transparent"
                        FocusRing { target: action; radius0: height / 2 }
                    }
                    GlassToolTip { text: slot.modelData.text; visible: action.hovered }
                }
            }
        }
    }
}
