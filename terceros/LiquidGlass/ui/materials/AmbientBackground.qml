pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes

// Ambient layer behind everything: gradient, soft color fields and thin rings.
// It is the only source the glass blurs, so it stays cheap and changes rarely.
Rectangle {
    id: root

    // Drift is opt-in: every moving frame re-blurs the backdrop.
    property bool animated: Theme.ambientMotion && !Theme.reducedMotion
                            && Window.window && Window.window.visibility !== Window.Minimized
                            && Window.window.visibility !== Window.Hidden
    property real phase: 0

    gradient: Gradient {
        GradientStop { position: 0; color: Colors.backgroundTop }
        GradientStop { position: 1; color: Colors.backgroundBottom }
    }

    NumberAnimation on phase {
        running: root.animated
        from: 0; to: 2 * Math.PI; duration: 24000; loops: Animation.Infinite
    }

    Repeater {
        model: [ { x: 0.12, y: 0.18, r: 0.42 }, { x: 0.86, y: 0.22, r: 0.36 },
                 { x: 0.72, y: 0.86, r: 0.46 }, { x: 0.22, y: 0.82, r: 0.32 } ]
        delegate: Shape {
            id: blob
            required property var modelData
            required property int index
            readonly property real size: Math.max(root.width, root.height) * modelData.r
            width: size; height: size
            x: root.width * modelData.x - size / 2 + Math.cos(root.phase + index) * size * 0.08
            y: root.height * modelData.y - size / 2 + Math.sin(root.phase + index * 2) * size * 0.08
            ShapePath {
                strokeColor: "transparent"
                fillGradient: RadialGradient {
                    centerX: blob.size / 2; centerY: blob.size / 2; centerRadius: blob.size / 2
                    focalX: centerX; focalY: centerY
                    GradientStop { position: 0; color: Colors.blobs[blob.index] }
                    GradientStop { position: 1; color: "transparent" }
                }
                PathAngleArc { centerX: blob.size / 2; centerY: blob.size / 2; radiusX: blob.size / 2; radiusY: blob.size / 2; sweepAngle: 360 }
            }
        }
    }

    Repeater {
        model: 3
        delegate: Rectangle {
            required property int index
            readonly property real size: Math.min(root.width, root.height) * (0.35 + index * 0.18)
            width: size; height: size; radius: size / 2
            x: root.width * 0.62 - size / 2; y: root.height * 0.42 - size / 2
            color: "transparent"
            border.width: 2
            border.color: Qt.rgba(1, 1, 1, Theme.dark ? 0.10 : 0.55)
        }
    }
}
