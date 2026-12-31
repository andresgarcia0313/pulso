import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.workspace.dbus as DBus

// Los seis medidores en el panel. Los números los mide Pulso; aquí solo se piden por D-Bus y se
// pintan. Al pulsar se abre su ventana de detalle.
PlasmoidItem {
    id: raiz

    readonly property bool abierto: vigia.registered
    property var informe: null
    property var estilo: null
    readonly property bool listo: abierto && informe !== null && estilo !== null

    Plasmoid.icon: "co.andres.Pulso"
    Plasmoid.status: PlasmaCore.Types.ActiveStatus
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    toolTipMainText: listo ? informe.veredicto : "Pulso está cerrado"
    toolTipSubText: listo ? informe.medidas.map(m => m.nombre + ": " + m.completo).join("\n") : "Púlsalo para abrirlo"
    preferredRepresentation: fullRepresentation

    function pedir(miembro, argumentos, usar) {
        const respuesta = DBus.SessionBus.asyncCall({ service: "co.andres.Pulso", path: "/co/andres/Pulso",
            iface: "co.andres.Pulso1", member: miembro, arguments: argumentos })
        respuesta.finished.connect(() => {
            if (!respuesta.isError && usar)
                usar(String(respuesta.values[0]))
        })
    }
    function leer(texto, anterior) {
        try { return JSON.parse(texto) } catch (e) { return anterior }
    }

    DBus.DBusServiceWatcher {
        id: vigia
        busType: DBus.BusType.Session
        watchedService: "co.andres.Pulso"
        onRegisteredChanged: raiz.informe = null
    }
    Timer {
        id: reloj
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: raiz.abierto
        onTriggered: {
            if (raiz.estilo === null)
                raiz.pedir("Estilo", [], t => raiz.estilo = raiz.leer(t, null))
            raiz.pedir("Estado", [], t => raiz.informe = raiz.leer(t, raiz.informe))
        }
    }
    Timer {   // entre cargador y batería cambia el ritmo
        interval: 30000
        repeat: true
        triggeredOnStart: true
        running: raiz.abierto
        onTriggered: raiz.pedir("Intervalo", [], t => reloj.interval = Number(t) || 1000)
    }

    fullRepresentation: Medidores {
        informe: raiz.listo ? raiz.informe : null
        estilo: raiz.estilo
        onPulsado: (x, y) => raiz.pedir("Alternar", [new DBus.int32(x), new DBus.int32(y)], null)
    }
}
