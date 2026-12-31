import CSensorHid
import Foundation
import Nucleo

/// Junta todos los sensores. Se usa siempre desde una misma cola.
public final class Muestreador {
    private var procesador = SensorProcesador()
    private let nucleos = ProcessInfo.processInfo.activeProcessorCount
    private let memoriaTotal = Double(ProcessInfo.processInfo.physicalMemory) / gibi

    private var disco = (usado: 0.0, total: 0.0)
    private var turnosDisco = 0

    public init() { _ = procesador.leer() }

    public func leer() -> Lectura {
        let grados = temperatura_chip()
        if turnosDisco == 0 { disco = Sistema.disco() } // cambia despacio y consultarlo es caro
        turnosDisco = (turnosDisco + 1) % 30
        return Lectura(
            temperatura: grados > 0 ? grados : nil,
            carga: Sistema.carga(), nucleos: nucleos, procesador: procesador.leer(),
            memoriaUsada: Sistema.memoriaUsada(), memoriaTotal: memoriaTotal,
            presion: Sistema.entero("kern.memorystatus_vm_pressure_level")
                .flatMap(Lectura.Presion.init(rawValue:)) ?? .normal,
            virtualUsada: Sistema.virtualUsada(), discoUsado: disco.usado, discoTotal: disco.total)
    }
}
