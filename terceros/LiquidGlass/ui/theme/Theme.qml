pragma Singleton
import QtQuick
import QtCore

// User preferences resolved against the platform hints. Every visual token derives from here,
// so light, dark and high contrast share one component tree.
QtObject {
    id: theme

    // "system" | "light" | "dark"
    property string colorMode: "system"
    // "system" | "on" | "off"
    property string contrastMode: "system"
    property string motionMode: "system"
    // "auto" | "high" | "balanced" | "performance"
    property string qualityMode: "auto"
    property bool ambientMotion: false
    // 0 ultraclear, 0.5 default, 1 fully tinted (macOS 27 slider); reduceTransparency makes glass opaque.
    property real transparency: 0.5
    property bool reduceTransparency: false
    // Global grading: 0 turns the edge lens off, 1 is the designed strength, 2 doubles it; same for blur.
    property real lensStrength: 1
    property real blurStrength: 1

    // Set by the window that owns the blurred backdrop; null means flat translucent fallback.
    property GlassBackdrop backdrop: null
    // Content the functional layer floats over (toolbars refract it); null = ambient only.
    property GlassBackdrop contentLayer: null
    // Asks every surface to recompute its geometry now; for grabs of windows that receive no frames.
    signal syncRequested()

    // Written by the frame meter when "auto" measures sustained drops.
    property string autoQuality: "high"

    readonly property bool dark: colorMode === "system"
                                 ? Qt.styleHints.colorScheme === Qt.ColorScheme.Dark
                                 : colorMode === "dark"
    readonly property bool highContrast: contrastMode === "system"
                                         ? Qt.styleHints.accessibility.contrastPreference === Qt.ContrastPreference.HighContrast
                                         : contrastMode === "on"
    readonly property bool reducedMotion: motionMode === "system"
                                          ? Qt.styleHints.accessibility.motionPreference === Qt.MotionPreference.ReducedMotion
                                          : motionMode === "on"
    readonly property string quality: qualityMode === "auto" ? autoQuality : qualityMode
    // Written by GlassBackdrop from its window's renderer; singletons cannot read GraphicsInfo.
    property bool gpuEffects: true

    readonly property Settings store: Settings {
        category: "appearance"
        property alias colorMode: theme.colorMode
        property alias contrastMode: theme.contrastMode
        property alias motionMode: theme.motionMode
        property alias qualityMode: theme.qualityMode
        property alias ambientMotion: theme.ambientMotion
        property alias transparency: theme.transparency
        property alias reduceTransparency: theme.reduceTransparency
        property alias lensStrength: theme.lensStrength
        property alias blurStrength: theme.blurStrength
    }
}
