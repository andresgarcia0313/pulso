/// Respuesta en una frase a «¿cómo está el Mac?».
public struct Veredicto: Sendable, Equatable {
    public let titulo: String
    public let detalle: String
    public let estado: Estado

    public init(_ medidas: [Medida]) {
        let peor = medidas.map(\.estado).max() ?? .normal
        titulo = switch peor {
        case .normal: "Todo en orden"
        case .exigido: "Trabajando fuerte"
        case .critico: "Sobrecargado"
        }
        let culpables = medidas.filter { $0.estado == peor && peor > .normal }
        estado = peor
        detalle = culpables.isEmpty ? "El Mac tiene capacidad de sobra."
            : Self.lista(culpables.map(\.indicador.nombre)) + " en nivel alto."
    }

    static func lista(_ nombres: [String]) -> String {
        let textos = nombres.enumerated().map { $0.offset == 0 ? $0.element : $0.element.lowercased() }
        guard textos.count > 1 else { return textos.first ?? "" }
        return textos.dropLast().joined(separator: ", ") + " y " + textos[textos.count - 1]
    }
}
