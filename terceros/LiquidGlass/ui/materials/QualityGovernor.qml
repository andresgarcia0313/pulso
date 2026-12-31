import QtQuick

// Counts the frames `window` actually presents and, while Theme.qualityMode is "auto", steps the
// quality down one level after two busy seconds below 75 % of the target rate. It wakes only
// while the window renders: an idle window costs nothing; `enabled: false` stops it entirely.
// Usage: QualityGovernor { window: myWindow }
QtObject {
    id: governor

    required property Window window
    property bool enabled: true
    property int fps: 0              // frames presented during the last busy second; 0 when idle
    property real targetFps: 60      // capacity reference, also on faster displays
    property int frames: 0
    property int lowStreak: 0

    function sample() {
        // A second with at most one frame is idle; often that frame is a label showing this rate.
        if (frames <= 1) {
            frames = 0
            fps = 0
            governor.tick.stop()
            return
        }
        fps = frames
        frames = 0
        // Seconds with few frames are idle or short animations and say nothing about capacity.
        const busy = fps >= 20
        lowStreak = busy && fps < 0.75 * targetFps ? lowStreak + 1 : 0
        if (enabled && Theme.qualityMode === "auto" && lowStreak >= 2 && Theme.autoQuality !== "performance") {
            Theme.autoQuality = Theme.autoQuality === "high" ? "balanced" : "performance"
            lowStreak = 0
            console.info("LiquidGlass: calidad automática reducida a", Theme.autoQuality, "con", fps, "FPS medidos")
        }
    }

    readonly property Timer tick: Timer { interval: 1000; repeat: true; onTriggered: governor.sample() }
    readonly property Connections counter: Connections {
        target: governor.enabled ? governor.window : null
        function onFrameSwapped() {
            governor.frames++
            if (!governor.tick.running)
                governor.tick.start()
        }
    }
}
