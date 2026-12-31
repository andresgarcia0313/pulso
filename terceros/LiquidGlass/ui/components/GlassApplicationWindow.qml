import QtQuick
import QtQuick.Controls.Basic

// Application window with everything glass needs already wired: ambient wallpaper as background,
// the shared blurred backdrop registered in Theme and "auto" quality that steps down when the GPU
// cannot keep up (QualityGovernor). A complete app is `GlassApplicationWindow { GlassButton { text: "Hola" } }`.
// Everything can be replaced: assign `background` (the backdrop follows it), point `backdropSource`
// at another item, or set `autoQuality: false` to keep Theme.qualityMode untouched.
ApplicationWindow {
    id: win

    // What the glass refracts and blurs; by default the window background.
    property Item backdropSource: background
    property bool autoQuality: true
    readonly property alias backdrop: sharedBackdrop

    width: 720
    height: 480
    visible: true
    color: Colors.backgroundTop
    title: Qt.application.name

    background: AmbientBackground {}

    GlassBackdrop {
        id: sharedBackdrop
        parent: win.backdropSource ? win.backdropSource.parent : win.contentItem
        source: win.backdropSource ?? win.contentItem
        z: -1
    }
    Component.onCompleted: Theme.backdrop = sharedBackdrop

    QualityGovernor { window: win; enabled: win.autoQuality }
}
