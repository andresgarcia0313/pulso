pragma Singleton
import QtQuick

// Color tokens. Fills that carry white text keep at least 4.5:1 contrast in both themes.
QtObject {
    readonly property bool dark: Theme.dark
    readonly property bool hc: Theme.highContrast

    readonly property color backgroundTop: dark ? "#0D1120" : "#E6ECF6"
    readonly property color backgroundBottom: dark ? "#1B1430" : "#F7EEE6"
    readonly property list<color> blobs: dark ? ["#2F5BD8", "#8E2FB3", "#0B8F6E", "#C9531A"]
                                              : ["#7CC4FF", "#E7A2F6", "#6EE3C1", "#FFC27D"]

    // Neutral on purpose: glass has no color of its own and takes the hue of what lies behind it.
    readonly property color glassTint: dark ? "#121316" : "#FFFFFF"
    readonly property color light: "#FFFFFF"
    readonly property color shadow: "#000000"

    readonly property color text: dark ? "#F3F5F9" : "#10131A"
    readonly property color textSecondary: dark ? Qt.rgba(0.95, 0.96, 0.98, hc ? 0.88 : 0.70)
                                                : Qt.rgba(0.06, 0.07, 0.10, hc ? 0.86 : 0.64)
    readonly property color textDisabled: dark ? Qt.rgba(0.95, 0.96, 0.98, 0.38) : Qt.rgba(0.06, 0.07, 0.10, 0.36)
    // Labels over adaptive glass pick one of these by the luminance behind them, not by the theme.
    readonly property color labelOnLight: "#10131A"
    readonly property color labelOnDark: "#F5F7FA"
    readonly property color separator: dark ? Qt.rgba(1, 1, 1, hc ? 0.30 : 0.12) : Qt.rgba(0, 0, 0, hc ? 0.30 : 0.10)

    readonly property color accentFill: "#0A62E8"
    readonly property color accentText: dark ? "#7DBBFF" : "#0954C8"
    readonly property color onFill: "#FFFFFF"
    readonly property color dangerFill: "#CC2A1E"
    readonly property color dangerText: dark ? "#FF8A80" : "#B42318"
    readonly property color successText: dark ? "#5BD99A" : "#0B7A43"
    readonly property color warningText: dark ? "#FFC266" : "#9A5B00"
    readonly property color focus: dark ? "#8CC4FF" : "#0A62E8"
    readonly property color track: dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.12)
    readonly property color scrim: Qt.rgba(0, 0, 0, dark ? 0.45 : 0.25)
}
