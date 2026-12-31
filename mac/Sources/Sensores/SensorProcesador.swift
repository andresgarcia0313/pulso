import Darwin

/// Uso medio del procesador en las últimas lecturas, para que el número no salte.
struct SensorProcesador {
    private static let ventana = 3
    private var anteriores: [(ocupado: UInt64, total: UInt64)] = []

    mutating func leer() -> Double {
        guard let ahora = Self.contadores() else { return 0 }
        defer {
            anteriores.append(ahora)
            if anteriores.count > Self.ventana { anteriores.removeFirst() }
        }
        guard let antes = anteriores.first, ahora.total > antes.total, ahora.ocupado >= antes.ocupado else { return 0 }
        return Double(ahora.ocupado - antes.ocupado) / Double(ahora.total - antes.total)
    }

    private static func contadores() -> (ocupado: UInt64, total: UInt64)? {
        var datos = host_cpu_load_info()
        var cuantos = mach_msg_type_number_t(
            MemoryLayout<host_cpu_load_info>.size / MemoryLayout<integer_t>.size)
        let resultado = withUnsafeMutablePointer(to: &datos) { puntero in
            puntero.withMemoryRebound(to: integer_t.self, capacity: Int(cuantos)) {
                host_statistics(anfitrion, HOST_CPU_LOAD_INFO, $0, &cuantos)
            }
        }
        guard resultado == KERN_SUCCESS else { return nil }
        let t = datos.cpu_ticks
        let ocupado = UInt64(t.0) + UInt64(t.1) + UInt64(t.3)
        return (ocupado, ocupado + UInt64(t.2))
    }
}
