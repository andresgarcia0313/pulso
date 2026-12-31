import Nucleo
import Sensores
import SwiftUI

/// Lo que se abre al hacer clic: primero la respuesta, después el porqué.
struct Panel: View {
    let medidas: [Medida]
    let consumidores: [Consumidor]
    var abrirMonitor: () -> Void = {}
    var salir: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            encabezado(Veredicto(medidas))
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8, alignment: .top), count: 3), spacing: 14) {
                ForEach(medidas) { Medidor(medida: $0) }
            }
            Divider()
            VStack(alignment: .leading, spacing: 8) {
                Text("Lo que más usa el procesador").font(.system(size: 13, weight: .semibold))
                ForEach(consumidores) { fila($0) }
            }
            HStack {
                Button("Abrir Monitor de Actividad", action: abrirMonitor)
                Spacer()
                Button("Salir de Pulso", action: salir)
            }
        }
        .padding(16)
        .frame(width: 344)
    }

    private func encabezado(_ v: Veredicto) -> some View {
        HStack(spacing: 10) {
            Image(systemName: v.estado.simbolo).font(.system(size: 26)).foregroundStyle(v.estado.color)
            VStack(alignment: .leading, spacing: 2) {
                Text(v.titulo).font(.system(size: 15, weight: .semibold))
                Text(v.detalle).font(.system(size: 12)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func fila(_ c: Consumidor) -> some View {
        HStack(spacing: 8) {
            Text(c.nombre).lineLimit(1).truncationMode(.middle).frame(maxWidth: .infinity, alignment: .leading)
            Capsule().fill(.primary.opacity(0.12)).frame(width: 80, height: 5)
                .overlay(alignment: .leading) {
                    Capsule().fill(.secondary).frame(width: max(80 * c.parte, 5), height: 5)
                }
            Text("\(Int((c.parte * 100).rounded())) %").monospacedDigit().foregroundStyle(.secondary)
                .frame(width: 38, alignment: .trailing)
        }
        .font(.system(size: 12))
        .accessibilityElement(children: .combine)
    }
}
