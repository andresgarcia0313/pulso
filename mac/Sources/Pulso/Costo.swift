import AppKit
import Nucleo
import Sensores

/// Mide cuánto procesador gasta la app en cada vuelta. Sirve para elegir la frecuencia con datos.
@MainActor enum Costo {
    static func medir() {
        let muestreador = Muestreador()
        repetir("lectura") { _ = muestreador.leer() }
        let medidas = Reglas.medidas(muestreador.leer())
        repetir("dibujo") { _ = DibujoBarra.imagen(medidas).cgImage(forProposedRect: nil, context: nil, hints: nil) }
    }

    private static func repetir(_ nombre: String, veces: Int = 200, _ trabajo: () -> Void) {
        let antes = consumido()
        for _ in 0..<veces { trabajo() }
        print(nombre, String(format: "%.3f ms de procesador por vez", (consumido() - antes) / Double(veces)))
    }

    private static func consumido() -> Double {
        var r = rusage()
        getrusage(RUSAGE_SELF, &r)
        return Double(r.ru_utime.tv_sec + r.ru_stime.tv_sec) * 1000 + Double(r.ru_utime.tv_usec + r.ru_stime.tv_usec) / 1000
    }
}
