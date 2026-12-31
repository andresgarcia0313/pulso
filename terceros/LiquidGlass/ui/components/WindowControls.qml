pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes

// macOS 27 traffic lights for a frameless window: close, minimize and zoom. The symbols appear while
// the group is hovered or focused; an inactive window shows neutral dots, as the platform does.
Row {
    id: root

    property bool symbolsVisible: hover.hovered || activeFocus
    readonly property list<var> actions: [
        { name: qsTr("Cerrar"), color: "#FF5F57", glyph: "M4.6 4.6L9.4 9.4M9.4 4.6L4.6 9.4", fill: false },
        { name: qsTr("Minimizar"), color: "#FEBC2E", glyph: "M4 7H10", fill: false },
        { name: qsTr("Maximizar"), color: "#28C840", glyph: "M4.3 9.7V5.6L8.4 9.7ZM9.7 4.3V8.4L5.6 4.3Z", fill: true }
    ]

    function trigger(index) {
        const w = Window.window
        if (!w)
            return
        if (index === 0)
            w.close()
        else if (index === 1)
            w.showMinimized()
        else if (w.visibility === Window.Maximized)
            w.showNormal()
        else
            w.showMaximized()
    }

    spacing: 8
    HoverHandler { id: hover }

    Repeater {
        model: root.actions
        delegate: Rectangle {
            id: light
            required property var modelData
            required property int index

            width: 14
            height: 14
            radius: 7
            color: root.Window.active || root.symbolsVisible ? modelData.color : Theme.dark ? "#4B4C52" : "#CFD0D5"
            border.width: 0.5
            border.color: Qt.rgba(0, 0, 0, Theme.dark ? 0.35 : 0.18)
            scale: tap.pressed ? 0.9 : 1
            Accessible.role: Accessible.Button
            Accessible.name: modelData.name
            Accessible.onPressAction: root.trigger(index)

            Shape {
                anchors.fill: parent
                visible: root.symbolsVisible
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: light.modelData.fill ? "transparent" : Qt.rgba(0.25, 0.05, 0, 0.75)
                    strokeWidth: 1.3
                    fillColor: light.modelData.fill ? Qt.rgba(0.02, 0.25, 0.05, 0.75) : "transparent"
                    capStyle: ShapePath.RoundCap
                    PathSvg { path: light.modelData.glyph }
                }
            }
            TapHandler { id: tap; onTapped: root.trigger(light.index) }
        }
    }
}
