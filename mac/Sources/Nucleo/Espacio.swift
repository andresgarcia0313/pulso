/// Cuánto muestra la barra según el espacio que deja el programa al frente.
/// Los menús largos pasan al otro lado de la muesca y macOS oculta lo que no cabe.
public enum Tamano: Int, Sendable, CaseIterable {
    case completo, medio, minimo

    public func elegir(_ medidas: [Medida]) -> [Medida] {
        switch self {
        case .completo: medidas
        case .medio: medidas.filter { [.carga, .procesador, .memoria].contains($0.indicador) }
        case .minimo:
            // Uno solo: el que peor esté; si todo está igual, la carga, que resume el equipo.
            medidas.max { peso($0) < peso($1) }.map { [$0] } ?? []
        }
    }

    private func peso(_ m: Medida) -> Int { m.estado.rawValue * 2 + (m.indicador == .carga ? 1 : 0) }
}

/// Recuerda qué tamaño cupo con cada programa, para no parpadear al volver a él.
public struct Espacio: Sendable {
    private var recordado: [String: Tamano] = [:]
    public private(set) var tamano: Tamano = .completo
    private var programa = ""

    public init() {}

    public mutating func alFrente(_ nuevo: String) {
        programa = nuevo
        tamano = recordado[nuevo] ?? .completo
    }

    /// No cupo: baja un tamaño. Devuelve `false` si ya no hay uno menor.
    public mutating func noCupo() -> Bool {
        guard let menor = Tamano(rawValue: tamano.rawValue + 1) else { return false }
        tamano = menor
        recordado[programa] = menor
        return true
    }

    /// Lo aprendido caduca: otros iconos pueden haber liberado espacio.
    public mutating func olvidar() { recordado.removeAll() }
}
