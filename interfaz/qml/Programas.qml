import QtQuick
import QtQuick.Layouts
import LiquidGlass

// Los cinco programas que más procesador usan. Reserva su alto para que la ventana no salte.
ColumnLayout {
    id: lista

    required property var programas
    spacing: Metrics.spacingSm

    Text {
        text: "Lo que más usa el procesador"
        color: Colors.text
        font { pixelSize: Metrics.fontBody; weight: Font.DemiBold }
    }
    Repeater {
        model: 5
        RowLayout {
            id: fila
            required property int index
            readonly property var dato: lista.programas[index] ?? null
            spacing: Metrics.spacingSm
            opacity: dato ? 1 : 0
            Accessible.role: Accessible.StaticText
            Accessible.name: dato ? dato.nombre + ", " + valor.text : ""
            Text {
                Layout.fillWidth: true
                text: fila.dato?.nombre ?? " "
                color: Colors.text
                font.pixelSize: Metrics.fontBody
                elide: Text.ElideMiddle
            }
            Rectangle {
                implicitWidth: 80
                implicitHeight: 5
                radius: 2.5
                color: Colors.track
                Rectangle {
                    width: Math.max(5, parent.width * (fila.dato?.porcentaje ?? 0) / 100)
                    height: parent.height
                    radius: 2.5
                    color: Colors.textSecondary
                }
            }
            Text {
                id: valor
                Layout.preferredWidth: 40
                horizontalAlignment: Text.AlignRight
                text: Math.round(fila.dato?.porcentaje ?? 0) + " %"
                color: Colors.textSecondary
                font { pixelSize: Metrics.fontBody; features: ({ "tnum": 1 }) }
            }
        }
    }
}
