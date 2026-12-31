pragma Singleton
import QtQuick

// Geometry, typography and motion tokens in logical units (Qt scales them per screen).
QtObject {
    readonly property real radiusXs: 8
    readonly property real radiusSm: 12
    readonly property real radiusMd: 16
    readonly property real radiusLg: 22
    readonly property real radiusXl: 28
    readonly property real radiusWindow: 26   // inset panels use radiusWindow minus their inset

    readonly property real controlHeightSm: 32
    readonly property real controlHeight: 40
    readonly property real controlHeightLg: 48
    readonly property real minHitTarget: 32

    readonly property real spacingXs: 4
    readonly property real spacingSm: 8
    readonly property real spacingMd: 12
    readonly property real spacingLg: 16
    readonly property real spacingXl: 24
    readonly property real spacingXxl: 32

    readonly property real border: Theme.highContrast ? 1.5 : 1
    readonly property real focusWidth: 2
    readonly property real iconSm: 16
    readonly property real icon: 20
    readonly property real iconLg: 24

    readonly property int fontCaption: 12
    readonly property int fontBody: 14
    readonly property int fontTitle: 17
    readonly property int fontHeadline: 24

    // Durations collapse to zero under reduced motion; information is never carried by motion alone.
    readonly property int durationFast: Theme.reducedMotion ? 0 : 120
    readonly property int durationNormal: Theme.reducedMotion ? 0 : 180
    readonly property int durationSlow: Theme.reducedMotion ? 0 : 260
    readonly property int easing: Easing.OutCubic
}
