import Testing
@testable import Pulso

@MainActor private final class Cuenta { var veces = 0 }

@Suite struct MotorTests {
    @Test func ritmoSegunLaEnergia() {
        #expect(Motor.intervalo(ahorro: false, bateria: false) == 1)
        #expect(Motor.intervalo(ahorro: false, bateria: true) == 2)
        #expect(Motor.intervalo(ahorro: true, bateria: true) == 5)
    }

    @Test @MainActor func unCambioDeEnergiaNoRompeLaPausa() async throws {
        let cuenta = Cuenta()
        let motor = Motor { _ in cuenta.veces += 1 }
        motor.arrancar()
        try await Task.sleep(for: .seconds(1.2))
        #expect(cuenta.veces >= 1)
        motor.pausar()
        motor.ajustarRitmo()
        try await Task.sleep(for: .seconds(0.3))
        let alPausar = cuenta.veces
        try await Task.sleep(for: .seconds(1.5))
        #expect(cuenta.veces == alPausar)
        motor.arrancar()
        try await Task.sleep(for: .seconds(1.2))
        #expect(cuenta.veces > alPausar)
        motor.pausar()
    }
}
