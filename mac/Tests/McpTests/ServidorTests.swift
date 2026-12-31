import Foundation
import Testing
@testable import Mcp

private struct Falla: Error {}
private func crear() -> Servidor { Servidor(nombre: "x", version: "1", herramientas: [
    .init(nombre: "eco", descripcion: "") { $0 },
    .init(nombre: "rota", descripcion: "") { _ in throw Falla() },
]) }

private func pedir(_ linea: String) throws -> [String: Any] {
    let respuesta = try #require(crear().responder(linea))
    let objeto = try JSONSerialization.jsonObject(with: Data(respuesta.utf8))
    return try #require(objeto as? [String: Any])
}

@Test func saludaConLaVersionPedida() throws {
    let r = try pedir(#"{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05"}}"#)
    #expect((r["result"] as? [String: Any])?["protocolVersion"] as? String == "2024-11-05")
}

@Test func lasNotificacionesNoSeResponden() {
    #expect(crear().responder(#"{"jsonrpc":"2.0","method":"notifications/initialized"}"#) == nil)
}

@Test func ejecutaYDevuelveLosDatos() throws {
    let r = try pedir(#"{"jsonrpc":"2.0","id":"a","method":"tools/call","params":{"name":"eco","arguments":{"n":3}}}"#)
    #expect(((r["result"] as? [String: Any])?["structuredContent"] as? [String: Any])?["n"] as? Int == 3)
    #expect(r["id"] as? String == "a")
}

@Test func losErroresNoTumbanElServidor() throws {
    #expect(((try pedir("no es json"))["error"] as? [String: Any])?["code"] as? Int == -32700)
    #expect(((try pedir(#"{"id":2,"method":"otro"}"#))["error"] as? [String: Any])?["code"] as? Int == -32601)
    #expect(((try pedir(#"{"id":3,"method":"tools/call","params":{"name":"nada"}}"#))["error"]) != nil)
    let rota = try pedir(#"{"id":4,"method":"tools/call","params":{"name":"rota"}}"#)
    #expect((rota["result"] as? [String: Any])?["isError"] as? Bool == true)
}
