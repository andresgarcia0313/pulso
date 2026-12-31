import Nucleo
import SwiftUI

/// Medidor grande del panel: anillo, valor, nombre y estado en palabras.
struct Medidor: View {
    let medida: Medida

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                arco(hasta: 1, .primary.opacity(0.12))
                arco(hasta: medida.fraccion, medida.estado.color)
                Text(medida.corto)
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                Image(systemName: medida.indicador.simboloBarra)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(nsColor: medida.indicador.tintaIcono))
                    .offset(y: 25)
            }
            .frame(width: 60, height: 60)
            VStack(spacing: 1) {
                Text(medida.indicador.nombre).font(.system(size: 12, weight: .medium))
                Text(medida.completo).font(.system(size: 11)).foregroundStyle(.secondary)
                if medida.estado > .normal {
                    Label(medida.estado.nombre, systemImage: medida.estado.simbolo)
                        .labelStyle(.titleAndIcon)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(medida.estado.color)
                }
            }
            .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .help(medida.explicacion)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(medida.indicador.nombre)
        .accessibilityValue("\(medida.completo), \(medida.estado.nombre)")
        .accessibilityHint(medida.explicacion)
    }

    /// La misma forma de velocímetro que en la barra de menús.
    private func arco(hasta fraccion: Double, _ color: some ShapeStyle) -> some View {
        Circle()
            .trim(from: 0, to: 0.75 * fraccion)
            .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
            .rotationEffect(.degrees(135))
    }
}
