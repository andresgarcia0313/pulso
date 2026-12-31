import QtQuick
import QtQuick.Controls.Basic

// Frameless window in the macOS 27 style: traffic lights, system move and resize, large corners that
// inset panels repeat concentrically (`concentric(inset)`) and a marked window shadow. Body and shadow
// are one pass of the glass shader over the shared ambient texture, drawn inside a transparent margin
// that also works as the resize border. Maximized or full screen drops the margin and the corners;
// `customFrame: false` restores the platform frame, so an app can offer it as a preference.
// `translucent: true` shows the desktop through the body: the compositor blurs it (SystemBackdrop),
// so the app draws no blur of its own; where nothing blurs, the tint rises until text stays readable.
// `refractDesktop: true` goes further where the platform lets an app read what is behind it (KDE
// Plasma, Windows): that image becomes the shared backdrop, so the body and every control bend and
// magnify the desktop.
ApplicationWindow {
    id: win

    property bool customFrame: true
    property bool translucent: false
    property bool refractDesktop: false
    readonly property bool refractingDesktop: translucent && refractDesktop && customFrame && desktop.supported
    // The platform draws shadow and corners itself (Windows 11 with Acrylic): no margin of our own.
    readonly property bool systemFrame: translucent && customFrame && systemBackdrop.active && systemBackdrop.systemFrame
    readonly property bool framed: customFrame && visibility !== Window.Maximized && visibility !== Window.FullScreen
    // Own copies of the paddings: compiled bindings do not track the window's padding signals.
    // Over the captured desktop the shadow falls on what is really behind: give it room to spread.
    readonly property real shadowMargin: !framed || systemFrame ? 0 : refractingDesktop ? 64 : 40
    readonly property real topMargin: shadowMargin * 0.7
    readonly property real bottomMargin: shadowMargin * 1.3
    readonly property real cornerRadius: !framed ? 0 : systemFrame ? 8 : Metrics.radiusWindow
    readonly property real titleBarHeight: 52
    readonly property alias windowControls: controls

    function concentric(inset) { return Math.max(0, cornerRadius - inset) }
    function edgesAt(px, py) {
        const t = 18
        return (px < shadowMargin + t ? Qt.LeftEdge : 0) | (px > width - shadowMargin - t ? Qt.RightEdge : 0)
             | (py < topMargin + t ? Qt.TopEdge : 0) | (py > height - bottomMargin - t ? Qt.BottomEdge : 0)
    }
    function cursorFor(e) {
        const h = e & (Qt.LeftEdge | Qt.RightEdge), v = e & (Qt.TopEdge | Qt.BottomEdge)
        if (h && v)
            return e === (Qt.LeftEdge | Qt.TopEdge) || e === (Qt.RightEdge | Qt.BottomEdge) ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor
        return h ? Qt.SizeHorCursor : v ? Qt.SizeVerCursor : Qt.ArrowCursor
    }

    flags: customFrame ? Qt.Window | Qt.FramelessWindowHint : Qt.Window
    color: customFrame ? "transparent" : Colors.backgroundTop
    leftPadding: shadowMargin
    rightPadding: shadowMargin
    topPadding: topMargin
    bottomPadding: bottomMargin

    background: Item {
        GlassMaterial {
            x: win.shadowMargin
            y: win.topMargin
            width: parent.width - 2 * win.shadowMargin
            height: parent.height - win.topMargin - win.bottomMargin
            visible: win.customFrame && (!win.translucent || win.refractingDesktop)
            radius: win.cornerRadius
            tint: Colors.backgroundTop
            overrides: win.refractingDesktop
                ? ({ fill: Theme.dark ? 0.32 : 0.26, frost: 0.55, rim: Theme.dark ? 0.30 : 0.60, shadowBlur: 58,
                     shadowOffset: 22, shadow: win.framed ? (Theme.dark ? 0.75 : 0.50) : 0 })
                : ({ tint: 0, fill: 1, refraction: 0, magnify: 0, dispersion: 0, frost: 0, saturation: 1,
                          dim: 0, highlight: 0, rim: Theme.dark ? 0.20 : 0.55, shadowBlur: 34, shadowOffset: 12,
                          shadow: win.framed ? (Theme.dark ? 0.62 : 0.36) : 0 })
        }
        Rectangle {
            x: win.shadowMargin
            y: win.topMargin
            width: parent.width - 2 * win.shadowMargin
            height: parent.height - win.topMargin - win.bottomMargin
            visible: win.customFrame && win.translucent && !win.refractingDesktop
            radius: win.cornerRadius
            color: Qt.alpha(Colors.backgroundTop, Theme.highContrast ? 0.97
                            : systemBackdrop.active ? (Theme.dark ? 0.55 : 0.45) : 0.84)
            border.width: win.systemFrame ? 0 : Metrics.border
            border.color: Qt.rgba(1, 1, 1, Theme.dark ? 0.20 : 0.55)
        }
        MouseArea {
            anchors.fill: parent
            enabled: win.framed
            hoverEnabled: true
            cursorShape: win.cursorFor(win.edgesAt(mouseX, mouseY))
            onPressed: mouse => {
                const e = win.edgesAt(mouse.x, mouse.y)
                if (e)
                    win.startSystemResize(e)
            }
        }
    }

    SystemBackdrop {
        id: systemBackdrop
        window: win
        enabled: win.translucent && win.customFrame && !win.refractingDesktop
        region: Qt.rect(win.shadowMargin, win.topMargin, win.width - 2 * win.shadowMargin,
                        win.height - win.topMargin - win.bottomMargin)
        radius: win.cornerRadius
        dark: Theme.dark
    }
    // Desktop refraction: the capture feeds the shared blur and lies only under the body, with its
    // corners. Around it the window stays truly transparent: the live desktop shows there and the
    // shadow falls on it.
    DesktopCapture {
        id: desktop
        parent: win.background
        x: win.shadowMargin
        y: win.topMargin
        width: parent.width - 2 * win.shadowMargin
        height: parent.height - win.topMargin - win.bottomMargin
        radius: win.cornerRadius
        z: -1
        enabled: win.refractingDesktop
    }
    Loader {
        id: desktopBackdrop
        parent: win.background
        active: win.refractingDesktop   // its textures exist only while they are used
        sourceComponent: GlassBackdrop { source: desktop }
    }
    Binding { target: Theme; property: "backdrop"; value: desktopBackdrop.item; when: desktopBackdrop.item && desktop.ready }
    WindowDragArea { z: -1; width: parent.width; height: win.titleBarHeight; visible: win.customFrame }
    WindowControls { id: controls; z: 100; x: 20; y: 19; visible: win.customFrame }
}
