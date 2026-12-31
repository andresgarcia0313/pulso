pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic

// Vertical navigation list for a sidebar. `model` items: { title, icon }. Arrow keys move between
// entries; the selection is a neutral pill with an accent icon and a bold label, as on macOS 27.
ListView {
    id: root

    signal activated(int index)

    implicitWidth: 208
    spacing: Metrics.spacingXs
    interactive: false
    keyNavigationEnabled: true
    focus: true
    activeFocusOnTab: true
    highlightMoveDuration: Metrics.durationNormal
    highlightFollowsCurrentItem: true
    Accessible.role: Accessible.List
    Accessible.name: qsTr("Navegación principal")

    highlight: Rectangle {
        radius: Metrics.radiusSm
        color: Qt.rgba(Colors.text.r, Colors.text.g, Colors.text.b, Theme.highContrast ? 0.18 : 0.09)
    }

    delegate: ItemDelegate {
        id: entry
        required property var modelData
        required property int index
        readonly property bool current: ListView.isCurrentItem

        width: ListView.view.width
        height: Metrics.controlHeightLg - 4
        hoverEnabled: true
        focusPolicy: Qt.NoFocus
        Accessible.name: modelData.title
        Accessible.role: Accessible.ListItem
        Accessible.selected: current
        onClicked: root.currentIndex = index

        contentItem: Row {
            leftPadding: Metrics.spacingSm
            spacing: Metrics.spacingMd
            GlassIcon {
                anchors.verticalCenter: parent.verticalCenter
                name: entry.modelData.icon
                color: entry.current ? Colors.accentText : Colors.text
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: entry.modelData.title
                color: Colors.text
                font.pixelSize: Metrics.fontBody
                font.weight: entry.current ? Font.DemiBold : Font.Medium
            }
        }
        background: Rectangle {
            radius: Metrics.radiusSm
            color: entry.hovered && !entry.current ? Colors.track : "transparent"
            FocusRing { target: root; radius0: Metrics.radiusSm; visible: entry.current && root.activeFocus }
        }
    }

    onCurrentIndexChanged: activated(currentIndex)
}
