import QtQuick
import QtQuick.Layouts

// Floating toolbar for the top of a content area. Content scrolls beneath it; the scroll edge
// effect blurs and fades that content where it meets the bar instead of painting a solid band.
Item {
    id: root

    default property alias items: row.data
    property real edgeExtent: 28   // how far the blur-and-fade band reaches below the controls
    property real radius: 0        // matches the window corner when the bar meets it

    implicitHeight: Metrics.controlHeightLg + 2 * Metrics.spacingSm
    Accessible.role: Accessible.ToolBar

    GlassMaterial {
        width: parent.width
        height: parent.height + root.edgeExtent
        variant: "scrollEdge"
        floating: true
        radius: root.radius
        shadowEnabled: false
    }

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.leftMargin: Metrics.spacingLg
        anchors.rightMargin: Metrics.spacingLg
        spacing: Metrics.spacingMd
    }
}
