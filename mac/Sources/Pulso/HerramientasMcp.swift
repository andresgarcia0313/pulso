import Foundation
import Mcp
import Nucleo
import Sensores

/// Lo mismo que muestra la barra, medido en el momento con las mismas reglas. No necesita la app abierta.
enum HerramientasMcp {
    static func servidor() -> Servidor {
        Servidor(nombre: "pulso", version: "1.0.0", herramientas: [
            .init(nombre: "rendimiento_estado",
                  descripcion: "Estado de este Mac ahora: temperatura, carga, procesador, memoria, memoria virtual y disco, "
                      + "cada uno con su valor y nivel (normal, alto o crítico), más un veredicto en una frase.") { _ in
                let muestreador = Muestreador() // nuevo en cada llamada: así no promedia desde la anterior
                Thread.sleep(forTimeInterval: 0.5) // el uso del procesador se mide entre dos instantes
                return estado(muestreador.leer())
            },
            .init(nombre: "rendimiento_programas",
                  descripcion: "Programas que más procesador usan en este Mac, como porcentaje del total.",
                  parametros: ["maximo": ["type": "integer", "minimum": 1, "maximum": 30, "default": 5]]) { a in
                let maximo = min(max(a["maximo"] as? Int ?? 5, 1), 30)
                return ["programas": Consumidores.leer(maximo: maximo).map {
                    ["nombre": $0.nombre, "pid": $0.id, "porcentaje": redondo($0.parte * 100)]
                }]
            },
        ])
    }

    static func estado(_ lectura: Lectura) -> [String: Any] {
        let medidas = Reglas.medidas(lectura)
        let veredicto = Veredicto(medidas)
        return [
            "veredicto": veredicto.titulo, "detalle": veredicto.detalle, "nivel": veredicto.estado.nombre,
            "medidas": medidas.map {
                ["id": $0.indicador.rawValue, "nombre": $0.indicador.nombre, "valor": $0.completo,
                 "nivel": $0.estado.nombre, "porcentaje_medidor": redondo($0.fraccion * 100)]
            },
            "crudo": crudo(lectura),
        ]
    }

    /// Unidades en el nombre, para que quien lo lea no tenga que adivinarlas.
    private static func crudo(_ l: Lectura) -> [String: Any] {
        ["temperatura_c": l.temperatura.map(redondo) ?? NSNull(), "carga_1min": redondo(l.carga), "nucleos": l.nucleos,
         "procesador_pct": redondo(l.procesador * 100), "memoria_usada_gb": redondo(l.memoriaUsada),
         "memoria_total_gb": redondo(l.memoriaTotal), "presion_memoria": l.presion.rawValue,
         "virtual_usada_gb": redondo(l.virtualUsada), "disco_usado_gb": redondo(l.discoUsado),
         "disco_total_gb": redondo(l.discoTotal)]
    }

    /// Decimal exacto: con `Double`, JSON escribiría 47.600000000000001.
    private static func redondo(_ v: Double) -> Any {
        v.isFinite ? NSDecimalNumber(string: String(format: "%.1f", v)) : NSNull()
    }
}
