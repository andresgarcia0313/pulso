import QtQuick
import QtQuick.Shapes

// Un medidor: arco con el nivel, número al centro e icono en la base. El mismo archivo se usa en el
// panel y en el elemento de Plasma, por eso solo depende de Qt Quick.
Item {
    id: medidor

    required property var medida
    required property var estilo
    required property bool oscuro
    property bool conIcono: true

    readonly property real lado: Math.min(width, height)
    readonly property real grosor: lado * 0.115
    readonly property bool critico: medida.nivel === "Crítico"
    readonly property color texto: critico || oscuro ? "#FFFFFF" : "#000000"
    readonly property color nivel: tinta(estilo.niveles[medida.nivel])

    function tinta(par) { return oscuro ? par.oscuro : par.claro }

    implicitWidth: 32
    implicitHeight: 32
    Accessible.role: Accessible.Indicator
    Accessible.name: medida.nombre + ": " + medida.completo + ", " + medida.nivel

    component Arco: ShapePath {
        property real parte: 1
        fillColor: "transparent"
        strokeWidth: medidor.grosor
        capStyle: ShapePath.RoundCap
        PathAngleArc {
            centerX: medidor.width / 2
            centerY: medidor.height / 2
            radiusX: (medidor.lado - medidor.grosor) / 2
            radiusY: radiusX
            startAngle: 135
            sweepAngle: 270 * parte
        }
    }

    Rectangle {
        anchors.centerIn: parent
        width: medidor.lado
        height: width
        radius: width / 2
        color: medidor.estilo.disco_critico
        visible: medidor.critico
    }
    Shape {
        anchors.fill: parent
        visible: !medidor.critico
        preferredRendererType: Shape.CurveRenderer
        Arco { strokeColor: Qt.alpha(medidor.texto, 0.22) }
        Arco { strokeColor: medidor.nivel; parte: Math.max(0.01, medidor.medida.fraccion) }
    }
    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: medidor.conIcono ? -medidor.lado * 0.10 : 0
        text: medidor.medida.corto
        color: medidor.texto
        font.pixelSize: Math.max(6, Math.round(medidor.lado * 0.43))
        font.weight: Font.DemiBold
        font.features: ({ "tnum": 1 })
    }
    Image {
        readonly property var dato: medidor.estilo.iconos[medidor.medida.id]
        readonly property color pintura: medidor.critico ? "#FFFFFF" : medidor.tinta(dato)
        anchors.horizontalCenter: parent.horizontalCenter
        y: (medidor.height + medidor.lado) / 2 - height * 1.02
        width: medidor.lado * 0.34
        height: width
        visible: medidor.conIcono
        sourceSize: Qt.size(width * 2, height * 2)
        source: "data:image/svg+xml;utf8," + encodeURIComponent(dato.svg.replace(/COLOR/g, pintura.toString()))
    }
}
