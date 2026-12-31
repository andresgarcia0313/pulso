import Darwin
import Foundation

/// Llamadas directas al núcleo de macOS: no lanzan procesos.
enum Sistema {
    static func entero(_ nombre: String) -> Int? {
        var valor: Int64 = 0
        var tamano = MemoryLayout<Int64>.size
        guard sysctlbyname(nombre, &valor, &tamano, nil, 0) == 0 else { return nil }
        return Int(valor)
    }

    static func virtualUsada() -> Double {
        var uso = xsw_usage()
        var tamano = MemoryLayout<xsw_usage>.size
        guard sysctlbyname("vm.swapusage", &uso, &tamano, nil, 0) == 0 else { return 0 }
        return Double(uso.xsu_used) / gibi
    }

    static func carga() -> Double {
        var promedios = [Double](repeating: 0, count: 3)
        return getloadavg(&promedios, 3) > 0 ? promedios[0] : 0
    }

    /// Memoria de apps + reservada + comprimida: la misma cuenta del Monitor de Actividad.
    static func memoriaUsada() -> Double {
        var datos = vm_statistics64()
        var cuantos = mach_msg_type_number_t(
            MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)
        let resultado = withUnsafeMutablePointer(to: &datos) { puntero in
            puntero.withMemoryRebound(to: integer_t.self, capacity: Int(cuantos)) {
                host_statistics64(anfitrion, HOST_VM_INFO64, $0, &cuantos)
            }
        }
        guard resultado == KERN_SUCCESS else { return 0 }
        let apps = Double(datos.internal_page_count) - Double(datos.purgeable_count)
        let paginas = apps + Double(datos.wire_count) + Double(datos.compressor_page_count)
        return paginas * Double(getpagesize()) / gibi
    }

    static func disco() -> (usado: Double, total: Double) {
        let claves: Set<URLResourceKey> = [.volumeTotalCapacityKey, .volumeAvailableCapacityForImportantUsageKey]
        guard let v = try? URL(fileURLWithPath: NSHomeDirectory()).resourceValues(forKeys: claves),
              let total = v.volumeTotalCapacity,
              let libre = v.volumeAvailableCapacityForImportantUsage else { return (0, 0) }
        return ((Double(total) - Double(libre)) / 1e9, Double(total) / 1e9) // GB decimales, como el Finder
    }
}

let gibi = 1_073_741_824.0
let anfitrion = mach_host_self() // se pide una vez: cada llamada reserva un puerto
