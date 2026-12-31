public enum Indicador: String, CaseIterable, Sendable {
    case temperatura, carga, procesador, memoria, virtual, disco

    public var nombre: String {
        switch self {
        case .temperatura: "Temperatura"
        case .carga: "Carga"
        case .procesador: "Procesador"
        case .memoria: "Memoria"
        case .virtual: "Memoria virtual"
        case .disco: "Disco"
        }
    }

    public var simbolo: String {
        switch self {
        case .temperatura: "thermometer.medium"
        case .carga: "hourglass"
        case .procesador: "cpu"
        case .memoria: "memorychip"
        case .virtual: "arrow.left.arrow.right"
        case .disco: "internaldrive"
        }
    }

    /// Versión maciza y simple, para que se distinga a 6 puntos.
    public var simboloBarra: String {
        switch self {
        case .temperatura: "thermometer.medium"
        case .carga: "hourglass"
        case .procesador: "cpu.fill"
        case .memoria: "memorychip.fill"
        case .virtual: "arrow.left.arrow.right"
        case .disco: "internaldrive.fill"
        }
    }
}

public enum Estado: Int, Comparable, Sendable {
    case normal, exigido, critico
    public static func < (a: Estado, b: Estado) -> Bool { a.rawValue < b.rawValue }

    /// `valor` pasa a exigido y a crítico al alcanzar cada umbral.
    public init(_ valor: Double, exigido: Double, critico: Double) {
        self = valor >= critico ? .critico : valor >= exigido ? .exigido : .normal
    }
}

/// Lo que se dibuja: ya interpretado, sin unidades crudas.
public struct Medida: Sendable, Equatable, Identifiable {
    public let indicador: Indicador
    public let fraccion: Double
    public let corto: String
    public let completo: String
    public let explicacion: String
    public let estado: Estado
    public var id: Indicador { indicador }
}
