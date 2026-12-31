import QtQuick
import QtQuick.Shapes

// Stroke icons on a 24-unit grid, drawn as vector paths: crisp at any scale, themed by `color`,
// tessellated once and no image decoding or texture memory.
Shape {
    id: root

    property string name
    property color color: Colors.text
    property real size: Metrics.icon

    readonly property var paths: ({
        search: "M10.5 4a6.5 6.5 0 1 0 0 13a6.5 6.5 0 1 0 0-13M15.5 15.5L20 20",
        plus: "M12 5v14M5 12h14",
        close: "M6 6l12 12M18 6L6 18",
        check: "M5 12.5l4.5 4.5L19 7",
        home: "M4 11l8-7l8 7M6 9.5V20h12V9.5",
        tasks: "M9 6h11M9 12h11M9 18h11M4 6h.5M4 12h.5M4 18h.5",
        grid: "M4 4h7v7H4zM13 4h7v7h-7zM4 13h7v7H4zM13 13h7v7h-7z",
        settings: "M4 7h9M17 7h3M4 17h3M11 17h9M15 5v4M9 15v4",
        sun: "M12 8a4 4 0 1 0 0 8a4 4 0 1 0 0-8M12 2.5v2M12 19.5v2M2.5 12h2M19.5 12h2M5.3 5.3l1.4 1.4M17.3 17.3l1.4 1.4M5.3 18.7l1.4-1.4M17.3 6.7l1.4-1.4",
        moon: "M19.5 14.5A8 8 0 1 1 9.5 4.5a6.5 6.5 0 0 0 10 10z",
        bell: "M6 16v-5a6 6 0 0 1 12 0v5l1.5 2h-15zM10 20.5a2 2 0 0 0 4 0",
        trash: "M5 7h14M10 7V5h4v2M7 7l1 13h8l1-13",
        more: "M6 12h.5M12 12h.5M18 12h.5",
        chevronDown: "M7 10l5 5l5-5",
        sparkle: "M12 4l1.8 5.2L19 11l-5.2 1.8L12 18l-1.8-5.2L5 11l5.2-1.8z",
        info: "M12 3a9 9 0 1 0 0 18a9 9 0 1 0 0-18M12 11v5M12 7.5h.5"
    })

    implicitWidth: size
    implicitHeight: size
    preferredRendererType: Shape.CurveRenderer
    Accessible.ignored: true

    ShapePath {
        scale: Qt.size(root.size / 24, root.size / 24)
        strokeColor: root.color
        strokeWidth: 1.8
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
        PathSvg { path: root.paths[root.name] ?? "" }
    }
}
