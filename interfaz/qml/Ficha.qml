import QtQuick
import QtQuick.Layouts
import LiquidGlass

// Un medidor grande con su nombre, su valor real y, si no es normal, su nivel en palabras.
ColumnLayout {
    id: ficha

    required property var medida
    required property var estilo
    readonly property var tinta: estilo.niveles[medida.nivel]

    spacing: 3
    Medidor {
        Layout.alignment: Qt.AlignHCenter
        Layout.bottomMargin: 3
        implicitWidth: 58
        implicitHeight: 58
        medida: ficha.medida
        estilo: ficha.estilo
        oscuro: Theme.dark
    }
    Text {
        Layout.alignment: Qt.AlignHCenter
        text: ficha.medida.nombre
        color: Colors.text
        font { pixelSize: Metrics.fontCaption; weight: Font.DemiBold }
    }
    Text {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: ficha.medida.completo
        color: Colors.textSecondary
        font.pixelSize: Metrics.fontCaption
        wrapMode: Text.Wrap
    }
    Text {
        Layout.alignment: Qt.AlignHCenter
        visible: ficha.medida.nivel !== "Normal"
        text: ficha.medida.nivel
        color: Theme.dark ? ficha.tinta.oscuro : ficha.tinta.claro
        font { pixelSize: Metrics.fontCaption; weight: Font.DemiBold }
    }
}
