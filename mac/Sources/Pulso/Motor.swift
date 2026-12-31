import AppKit
import IOKit.ps
import Nucleo
import Sensores

/// Mide a ritmo fijo fuera del hilo principal y entrega cada resultado a la interfaz.
/// Todo su estado se toca solo desde `cola`.
final class Motor: @unchecked Sendable {
    /// Una vez por segundo se siente en vivo; a batería cada dos, y cada cinco en modo de bajo consumo.
    static func intervalo(ahorro: Bool, bateria: Bool) -> Double { ahorro ? 5 : bateria ? 2 : 1 }

    private static func intervaloActual() -> Double {
        let fuente = IOPSGetProvidingPowerSourceType(nil)?.takeUnretainedValue() as String?
        return intervalo(ahorro: ProcessInfo.processInfo.isLowPowerModeEnabled, bateria: fuente == kIOPMBatteryPowerKey)
    }

    private let cola = DispatchQueue(label: "co.andres.pulso.motor", qos: .utility)
    private let muestreador = Muestreador()
    private let entregar: @MainActor @Sendable ([Medida]) -> Void
    private var reloj: DispatchSourceTimer?
    private var vueltas = 0
    private var pausado = false

    init(entregar: @escaping @MainActor @Sendable ([Medida]) -> Void) { self.entregar = entregar }

    func arrancar() {
        cola.async { [self] in
            pausado = false
            programar()
        }
    }

    func pausar() {
        cola.async { [self] in
            pausado = true
            reloj?.cancel()
            reloj = nil
        }
    }

    /// Cambió la energía: ajusta el ritmo, pero no despierta una pausa por pantalla apagada.
    func ajustarRitmo() { cola.async { [self] in programar() } }

    private func programar() {
        guard !pausado else { return }
        reloj?.cancel()
        let cada = Self.intervaloActual()
        let nuevo = DispatchSource.makeTimerSource(queue: cola)
        nuevo.schedule(deadline: .now() + 0.2, repeating: cada, leeway: .milliseconds(Int(cada * 100)))
        nuevo.setEventHandler { [self] in
            let medidas = Reglas.medidas(muestreador.leer())
            DispatchQueue.main.async { [entregar] in entregar(medidas) }
            vueltas += 1 // conectar o quitar el cargador cambia el ritmo a los pocos segundos
            if vueltas % 10 == 0, Self.intervaloActual() != cada { programar() }
        }
        reloj = nuevo
        nuevo.resume()
    }
}
