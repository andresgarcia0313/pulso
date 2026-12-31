import AppKit
import Nucleo
import SwiftUI

/// Un color significa una sola cosa: el estado. Variantes oscuras y claras para que se lea en ambas.
extension Estado {
    var tinta: NSColor {
        switch self {
        case .normal: .adaptable(claro: 0x1E8E3E, oscuro: 0x4BE373)
        case .exigido: .adaptable(claro: 0xA34700, oscuro: 0xFFB84D)
        case .critico: .adaptable(claro: 0xC9000F, oscuro: 0xFF7A70)
        }
    }

    var color: Color { Color(nsColor: tinta) }

    /// Forma distinta por estado, para no depender del color.
    var simbolo: String {
        switch self {
        case .normal: "checkmark.circle.fill"
        case .exigido: "exclamationmark.circle.fill"
        case .critico: "exclamationmark.triangle.fill"
        }
    }

    var nombre: String {
        switch self {
        case .normal: "Normal"
        case .exigido: "Alto"
        case .critico: "Crítico"
        }
    }
}

/// Color propio de cada icono. Ninguno usa verde, naranja ni rojo, que quedan para el estado.
extension Indicador {
    var tintaIcono: NSColor {
        switch self {
        case .temperatura: .adaptable(claro: 0xB0257F, oscuro: 0xFFA3E0)
        case .carga: .adaptable(claro: 0x6B3FC9, oscuro: 0xD3C2FF)
        case .procesador: .adaptable(claro: 0x00708F, oscuro: 0x7DEBFF)
        case .memoria: .adaptable(claro: 0x7A6200, oscuro: 0xFFF176)
        case .virtual: .adaptable(claro: 0x2459C4, oscuro: 0xB5D4FF)
        case .disco: .adaptable(claro: 0x55606B, oscuro: 0xFFFFFF)
        }
    }
}

extension NSColor {
    /// Rojo de fondo con texto blanco encima: 6,0:1.
    static let discoCritico = NSColor(hex: 0xC9000F)

    static func adaptable(claro: Int, oscuro: Int) -> NSColor {
        NSColor(name: nil) { apariencia in
            let esOscura = apariencia.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            return NSColor(hex: esOscura ? oscuro : claro)
        }
    }

    convenience init(hex: Int) {
        self.init(srgbRed: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255,
                  blue: Double(hex & 255) / 255, alpha: 1)
    }
}
