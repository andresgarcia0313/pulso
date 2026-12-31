/// Datos crudos de un instante. Los llena `Sensores`; aquí no se consulta el sistema.
public struct Lectura: Sendable, Equatable {
    public var temperatura: Double?
    public var carga: Double
    public var nucleos: Int
    public var procesador: Double
    public var memoriaUsada: Double
    public var memoriaTotal: Double
    public var presion: Presion
    public var virtualUsada: Double
    public var discoUsado: Double
    public var discoTotal: Double

    public enum Presion: Int, Sendable { case normal = 1, alta = 2, critica = 4 }

    public init(temperatura: Double?, carga: Double, nucleos: Int, procesador: Double,
                memoriaUsada: Double, memoriaTotal: Double, presion: Presion,
                virtualUsada: Double, discoUsado: Double, discoTotal: Double) {
        self.temperatura = temperatura
        self.carga = carga
        self.nucleos = nucleos
        self.procesador = procesador
        self.memoriaUsada = memoriaUsada
        self.memoriaTotal = memoriaTotal
        self.presion = presion
        self.virtualUsada = virtualUsada
        self.discoUsado = discoUsado
        self.discoTotal = discoTotal
    }
}
