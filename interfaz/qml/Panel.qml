import QtQuick
import QtQuick.Layouts
import LiquidGlass

// Lo que se abre al pulsar: primero la respuesta, después el porqué.
GlassWindow {
    id: panel

    required property var puente
    readonly property var informe: puente.informe
    readonly property var formas: ({ "Normal": "M4.5 8.3l2.4 2.4 4.6-5", "Alto": "M8 4.5v4.2M8 11.2v.1",
                                     "Crítico": "M8 4.5v4.2M8 11.2v.1" })

    translucent: true
    windowControls.visible: false
    flags: Qt.Tool | Qt.FramelessWindowHint
    title: "Pulso"
    width: 372 + 2 * shadowMargin
    height: cuerpo.implicitHeight + 2 * Metrics.spacingLg + topMargin + bottomMargin
    minimumWidth: width
    maximumWidth: width
    visible: false
    onActiveChanged: if (!active && visible) close()

    // Refuerzo del vidrio: el texto se lee aunque detrás haya un fondo del tono contrario.
    Rectangle {
        anchors.fill: parent
        radius: panel.cornerRadius
        color: Qt.alpha(Colors.backgroundTop, Theme.dark ? 0.68 : 0.88)
    }
    ColumnLayout {
        id: cuerpo
        anchors { fill: parent; margins: Metrics.spacingLg }
        spacing: Metrics.spacingLg

        RowLayout {
            spacing: Metrics.spacingMd
            Accessible.role: Accessible.StaticText
            Accessible.name: panel.informe.veredicto + ". " + panel.informe.detalle
            Image {
                readonly property var par: panel.puente.estilo.niveles[panel.informe.nivel]
                readonly property string tinta: Theme.dark ? par.oscuro : par.claro
                sourceSize: Qt.size(56, 56)
                Layout.preferredWidth: 28
                Layout.preferredHeight: 28
                source: "data:image/svg+xml;utf8," + encodeURIComponent(
                    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16'><circle cx='8' cy='8' r='7.5' fill='" + tinta
                    + "'/><path d='" + panel.formas[panel.informe.nivel] + "' fill='none' stroke='"
                    + (Theme.dark ? "#10131A" : "#FFFFFF") + "' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'/></svg>")
            }
            ColumnLayout {
                spacing: 2
                Text {
                    text: panel.informe.veredicto
                    color: Colors.text
                    font { pixelSize: Metrics.fontTitle; weight: Font.DemiBold }
                }
                Text {
                    Layout.fillWidth: true
                    text: panel.informe.detalle
                    color: Colors.textSecondary
                    font.pixelSize: Metrics.fontBody
                    wrapMode: Text.Wrap
                }
            }
        }

        GridLayout {
            columns: 3
            columnSpacing: Metrics.spacingSm
            rowSpacing: Metrics.spacingLg
            Repeater {
                model: panel.informe.medidas.length
                Ficha {
                    required property int index
                    medida: panel.informe.medidas[index]
                    estilo: panel.puente.estilo
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.alignment: Qt.AlignTop
                }
            }
        }
        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Colors.separator }
        Programas { Layout.fillWidth: true; programas: panel.puente.programas }
        RowLayout {
            GlassButton { text: "Abrir monitor del sistema"; onClicked: panel.puente.abrirMonitor() }
            Item { Layout.fillWidth: true }
            GlassButton { text: "Salir de Pulso"; onClicked: panel.puente.salir() }
        }
    }
    Shortcut { sequence: "Esc"; onActivated: panel.close() }
}
