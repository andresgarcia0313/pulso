import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Fila (o columna, en un panel vertical) de medidores.
MouseArea {
    id: area

    required property var informe
    required property var estilo
    signal pulsado(int x, int y)

    readonly property bool vertical: height > width * 1.5 && width < 120
    readonly property real lado: Math.max(20, Math.min(vertical ? width : height, 40) - 4)
    readonly property bool oscuro: Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor)
                                   === Kirigami.ColorUtils.Dark
    readonly property int cuantos: informe ? informe.medidas.length : 1

    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.Window
    Layout.minimumWidth: vertical ? 0 : cuantos * (lado + rejilla.columnSpacing)
    Layout.maximumWidth: vertical ? Infinity : Layout.minimumWidth
    Layout.minimumHeight: vertical ? cuantos * (lado + rejilla.rowSpacing) : 0
    Accessible.role: Accessible.Button
    Accessible.name: informe ? "Pulso: " + informe.veredicto : "Pulso está cerrado"
    onClicked: {
        // El ancla es el borde del panel que mira al escritorio, para no abrir la ventana encima.
        const centro = mapToGlobal(width / 2, height / 2)
        const mitad = 200   // media ventana de detalle, para un panel vertical
        if (vertical)
            centro.x = Screen.virtualX + (centro.x < Screen.virtualX + Screen.width / 2 ? Window.width + mitad : Screen.width - Window.width - mitad)
        else
            centro.y = Screen.virtualY + (centro.y < Screen.virtualY + Screen.height / 2 ? Window.height : Screen.height - Window.height)
        pulsado(Math.round(centro.x), Math.round(centro.y))
    }

    GridLayout {
        id: rejilla
        anchors.centerIn: parent
        flow: area.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
        rows: area.vertical ? -1 : 1
        columns: area.vertical ? 1 : -1
        columnSpacing: 5
        rowSpacing: 5
        Repeater {
            model: area.informe ? area.cuantos : 0
            Medidor {
                required property int index
                implicitWidth: area.lado
                implicitHeight: area.lado
                medida: area.informe.medidas[index]
                estilo: area.estilo
                oscuro: area.oscuro
            }
        }
    }
    Kirigami.Icon {
        anchors.centerIn: parent
        width: area.lado
        height: width
        source: "co.andres.Pulso"
        visible: !area.informe
        opacity: 0.6
    }
}
