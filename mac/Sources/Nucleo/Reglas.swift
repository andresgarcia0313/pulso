import Foundation

/// Convierte una lectura en las seis medidas. Todos los umbrales viven aquí.
public enum Reglas {
    public static func medidas(_ l: Lectura) -> [Medida] {
        [temperatura(l), carga(l), procesador(l), memoria(l), virtual(l), disco(l)]
    }

    static func temperatura(_ l: Lectura) -> Medida {
        guard let grados = l.temperatura else {
            return medida(.temperatura, 0, "-", "Sin dato", "Este Mac no informa su temperatura.", .normal)
        }
        return medida(.temperatura, (grados - 30) / 70, entero(grados), "\(entero(grados)) °C",
                      "Qué tan caliente está el chip.", Estado(grados, exigido: 85, critico: 98))
    }

    static func carga(_ l: Lectura) -> Medida {
        let porNucleo = proporcion(l.carga, Double(l.nucleos))
        return medida(.carga, porNucleo, dosCifras(l.carga), "\(entero(l.carga)), ideal hasta \(l.nucleos)",
                      "Tareas pidiendo turno. Por encima de \(l.nucleos), algunas esperan.",
                      Estado(porNucleo, exigido: 1.2, critico: 2))
    }

    static func procesador(_ l: Lectura) -> Medida {
        medida(.procesador, l.procesador, dosCifras(l.procesador * 100), porcentaje(l.procesador) + " en uso",
               "Cuánto del procesador se está usando.",
               Estado(l.procesador, exigido: 0.8, critico: 0.95))
    }

    static func memoria(_ l: Lectura) -> Medida {
        let parte = proporcion(l.memoriaUsada, l.memoriaTotal)
        let estado: Estado = switch l.presion {
        case .normal: .normal
        case .alta: .exigido
        case .critica: .critico
        }
        return medida(.memoria, parte, dosCifras(parte * 100),
                      "\(gigas(l.memoriaUsada)) de \(gigas(l.memoriaTotal)) GB",
                      "El color sale del aviso de macOS, no del porcentaje.", estado)
    }

    static func virtual(_ l: Lectura) -> Medida {
        let parte = proporcion(l.virtualUsada, l.memoriaTotal)
        return medida(.virtual, parte, dosCifras(l.virtualUsada), "\(gigas(l.virtualUsada)) GB",
                      "Lo que no cupo en la memoria y pasó al disco, que es más lento.",
                      Estado(parte, exigido: 0.5, critico: 1))
    }

    static func disco(_ l: Lectura) -> Medida {
        let parte = proporcion(l.discoUsado, l.discoTotal)
        return medida(.disco, parte, dosCifras(parte * 100),
                      "\(entero(l.discoTotal - l.discoUsado)) GB libres",
                      "Espacio ocupado del disco del Mac.", Estado(parte, exigido: 0.85, critico: 0.95))
    }

    private static func medida(_ i: Indicador, _ fraccion: Double, _ corto: String, _ completo: String,
                               _ explicacion: String, _ estado: Estado) -> Medida {
        Medida(indicador: i, fraccion: min(max(fraccion.isFinite ? fraccion : 0, 0), 1),
               corto: corto, completo: completo, explicacion: explicacion, estado: estado)
    }
}
