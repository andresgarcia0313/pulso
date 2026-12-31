import QtQuick
import QtQuick.Controls.Basic

// Progress on a glass groove. Determinate width follows `value`; the indeterminate sweep runs
// only while visible, and becomes a static half bar under reduced motion.
ProgressBar {
    id: control

    property string label
    implicitHeight: 8
    Accessible.name: label

    background: GlassMaterial {
        implicitWidth: 200
        variant: "interactive"
        radius: height / 2
        shadowEnabled: false
        tintStrength: 0.5
    }

    contentItem: Item {
        clip: true
        Rectangle {
            id: bar
            height: parent.height
            radius: height / 2
            color: Colors.accentFill
            width: control.indeterminate ? parent.width * 0.35 : control.visualPosition * parent.width
            Behavior on width { enabled: !control.indeterminate; NumberAnimation { duration: Metrics.durationNormal } }
        }
        NumberAnimation {
            target: bar
            property: "x"
            from: -bar.width
            to: control.width
            duration: 1400
            loops: Animation.Infinite
            running: control.indeterminate && control.visible && !Theme.reducedMotion
                     && control.Window.window && control.Window.window.visibility !== Window.Minimized
            onRunningChanged: if (!running) bar.x = 0
        }
    }
}
