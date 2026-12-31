import QtQuick

// Software renderer or no backdrop: honest translucency with the material's tint and rim, no blur or lens.
Rectangle {
    required property GlassMaterial material

    radius: material.radius
    color: Qt.rgba(material.tint.r, material.tint.g, material.tint.b,
                   material.tintStrength >= 0 ? Math.max(material.tintStrength, material.profile.fill) : material.profile.fill)
    border.width: Metrics.border
    border.color: Qt.rgba(1, 1, 1, Math.min(1, material.profile.rim + material.lightBoost))
}
