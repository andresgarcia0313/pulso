import QtQuick

// A glass button that morphs into a panel, as toolbar buttons become menus in macOS 27. One
// GlassMaterial follows a spring between both frames and corner radii; while it moves, the button's
// slot is its merge partner, so the panel peels off the button like liquid. Reduced motion jumps.
// Space, Enter or a tap opens it; Esc, a tap outside or `close()` brings it back.
FocusScope {
    id: root

    property string text
    property string iconName: ""
    property bool expanded: false
    property real expandedWidth: 240
    property real expandedHeight: 200
    property point expandedOffset: Qt.point(0, 0)   // panel origin relative to the button
    property real expandedRadius: Metrics.radiusXl
    property string variant: "elevated"
    property GlassBackdrop contentLayer: null   // null refracts the ambient backdrop
    property bool adaptiveLabels: false
    readonly property color labelColor: glass.labelColor
    default property alias content: panel.data

    property real progress: expanded ? 1 : 0
    Behavior on progress { enabled: !Theme.reducedMotion; SpringAnimation { spring: 3.4; damping: 0.34; epsilon: 0.002 } }
    readonly property bool morphing: Math.abs(progress - (expanded ? 1 : 0)) > 0.002

    function open() { expanded = true; forceActiveFocus() }
    function close() { expanded = false }
    function toggle() { if (expanded) close(); else open() }
    function mix(a, b) { return a + (b - a) * progress }

    implicitWidth: face.implicitWidth + 2 * Metrics.spacingLg; implicitHeight: Metrics.controlHeight
    z: progress > 0.001 ? 10 : 0
    activeFocusOnTab: true
    Accessible.role: Accessible.ButtonMenu
    Accessible.name: text
    Keys.onSpacePressed: toggle()
    Keys.onReturnPressed: toggle()
    Keys.onEscapePressed: close()

    Item { id: slot; width: root.width; height: root.height }

    GlassMaterial {
        id: glass
        x: root.mix(0, root.expandedOffset.x)
        y: root.mix(0, root.expandedOffset.y)
        width: Math.max(8, root.mix(root.width, root.expandedWidth))
        height: Math.max(8, root.mix(root.height, root.expandedHeight))
        radius: root.mix(root.height / 2, root.expandedRadius)
        variant: root.variant
        contentLayer: root.contentLayer
        adaptiveLabels: root.adaptiveLabels
        pointerLight: true
        partner: root.morphing ? slot : null
        blend: 20
        lightBoost: hover.hovered && !root.expanded ? 0.14 : 0
    }

    Row {
        id: face
        anchors.centerIn: slot
        spacing: Metrics.spacingSm
        opacity: Math.max(0, 1 - 2.5 * root.progress)
        GlassIcon { anchors.verticalCenter: parent.verticalCenter; visible: root.iconName !== ""; name: root.iconName; color: root.labelColor }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.text; color: root.labelColor
            font.pixelSize: Metrics.fontBody; font.weight: Font.Medium
        }
    }

    Item {   // clips to the glass while it grows; the rows keep their final layout
        x: glass.x + Metrics.spacingSm
        y: glass.y + Metrics.spacingSm
        width: Math.max(0, glass.width - 2 * Metrics.spacingSm)
        height: Math.max(0, glass.height - 2 * Metrics.spacingSm)
        clip: root.morphing
        opacity: Math.min(1, Math.max(0, (root.progress - 0.45) / 0.55))
        visible: opacity > 0   // a hidden panel must not take taps meant for what lies beneath
        Item { id: panel; width: root.expandedWidth - 2 * Metrics.spacingSm; height: root.expandedHeight - 2 * Metrics.spacingSm }
    }

    HoverHandler { id: hover }
    TapHandler { enabled: !root.expanded; onTapped: root.open() }

    // Taps anywhere else close the panel and still reach what they hit.
    MouseArea {
        parent: root.Window.window ? root.Window.window.contentItem : root
        anchors.fill: parent
        z: 1000
        enabled: root.expanded
        onPressed: mouse => {
            if (!glass.contains(mapToItem(glass, mouse.x, mouse.y)))
                root.close()
            mouse.accepted = false
        }
    }
    FocusRing { target: root; radius0: root.height / 2; visible: root.activeFocus && !root.expanded }
}
