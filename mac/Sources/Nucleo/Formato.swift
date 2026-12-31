import Foundation

private let colombia = Locale(identifier: "es_CO")

func proporcion(_ parte: Double, _ total: Double) -> Double { total > 0 ? parte / total : 0 }

func entero(_ valor: Double) -> String { String(Int(valor.isFinite ? valor.rounded() : 0)) }

/// En la barra caben dos cifras; el valor real siempre está en el panel.
func dosCifras(_ valor: Double) -> String { entero(min(max(valor, 0), 99)) }

func porcentaje(_ fraccion: Double) -> String { "\(entero(fraccion * 100)) %" }

func gigas(_ valor: Double) -> String {
    valor.formatted(.number.precision(.fractionLength(0...1)).locale(colombia))
}
