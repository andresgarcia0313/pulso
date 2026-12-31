import Foundation

public struct Consumidor: Sendable, Equatable, Identifiable {
    public let id: Int
    public let nombre: String
    /// Parte de todo el procesador del Mac, de 0 a 1.
    public let parte: Double

    public init(id: Int, nombre: String, parte: Double) {
        self.id = id
        self.nombre = nombre
        self.parte = parte
    }
}

/// Programas que más procesador usan, sumando los procesos del mismo nombre. Lanza `ps`: solo se llama con el panel abierto.
public enum Consumidores {
    public static func leer(maximo: Int = 4) -> [Consumidor] {
        let ps = Process()
        let salida = Pipe()
        ps.executableURL = URL(fileURLWithPath: "/bin/ps")
        ps.arguments = ["-Aceo", "pid=,pcpu=,comm=", "-r"]
        ps.environment = ["LC_ALL": "C"]
        ps.standardOutput = salida
        ps.standardError = FileHandle.nullDevice
        guard (try? ps.run()) != nil else { return [] }
        let datos = salida.fileHandleForReading.readDataToEndOfFile()
        ps.waitUntilExit()
        return interpretar(String(decoding: datos, as: UTF8.self), maximo: maximo,
                           nucleos: ProcessInfo.processInfo.activeProcessorCount)
    }

    static func interpretar(_ texto: String, maximo: Int, nucleos: Int) -> [Consumidor] {
        var suma: [String: (id: Int, uso: Double)] = [:]
        for linea in texto.split(separator: "\n") {
            let campos = linea.split(separator: " ", maxSplits: 2, omittingEmptySubsequences: true)
            guard campos.count == 3, let id = Int(campos[0]), let uso = Double(campos[1]) else { continue }
            // `ps` pone entre paréntesis los procesos que están terminando.
            let nombre = campos[2].trimmingCharacters(in: CharacterSet(charactersIn: " ()"))
            suma[nombre] = (suma[nombre]?.id ?? id, (suma[nombre]?.uso ?? 0) + uso)
        }
        return suma.sorted { ($0.value.uso, $1.key) > ($1.value.uso, $0.key) }.prefix(max(maximo, 0)).map {
            Consumidor(id: $0.value.id, nombre: $0.key, parte: min($0.value.uso / 100 / Double(max(nucleos, 1)), 1))
        }
    }
}
