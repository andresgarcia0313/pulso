import Foundation

/// Servidor MCP mínimo por entrada y salida estándar: un mensaje JSON por línea.
public struct Servidor {
    public struct Herramienta {
        let nombre: String, descripcion: String, parametros: [String: Any]
        let ejecutar: ([String: Any]) throws -> Any

        public init(nombre: String, descripcion: String, parametros: [String: Any] = [:],
                    ejecutar: @escaping ([String: Any]) throws -> Any) {
            self.nombre = nombre
            self.descripcion = descripcion
            self.parametros = parametros
            self.ejecutar = ejecutar
        }
    }

    let nombre: String, version: String, herramientas: [Herramienta]

    public init(nombre: String, version: String, herramientas: [Herramienta]) {
        self.nombre = nombre
        self.version = version
        self.herramientas = herramientas
    }

    public func atender() {
        while let linea = readLine() {
            autoreleasepool { // sin esto, lo temporal se acumula mientras viva el proceso
                guard let respuesta = responder(linea) else { return }
                FileHandle.standardOutput.write(Data((respuesta + "\n").utf8))
            }
        }
    }

    /// `nil` cuando el mensaje es una notificación y no lleva respuesta.
    public func responder(_ linea: String) -> String? {
        guard let mensaje = try? JSONSerialization.jsonObject(with: Data(linea.utf8)) as? [String: Any] else {
            return texto(["jsonrpc": "2.0", "id": NSNull(), "error": falla(-32700, "JSON inválido")])
        }
        guard let id = mensaje["id"] else { return nil }
        let datos = mensaje["params"] as? [String: Any] ?? [:]
        var salida: [String: Any] = ["jsonrpc": "2.0", "id": id]
        switch mensaje["method"] as? String {
        case "initialize":
            salida["result"] = ["protocolVersion": datos["protocolVersion"] as? String ?? "2025-06-18",
                                "capabilities": ["tools": [String: Any]()],
                                "serverInfo": ["name": nombre, "version": version]]
        case "ping": salida["result"] = [String: Any]()
        case "tools/list": salida["result"] = ["tools": herramientas.map(ficha)]
        case "tools/call":
            if let h = herramientas.first(where: { $0.nombre == datos["name"] as? String }) {
                salida["result"] = llamar(h, datos["arguments"] as? [String: Any] ?? [:])
            } else {
                salida["error"] = falla(-32602, "Herramienta desconocida")
            }
        default: salida["error"] = falla(-32601, "Método no disponible")
        }
        return texto(salida)
    }

    private func ficha(_ h: Herramienta) -> [String: Any] {
        ["name": h.nombre, "description": h.descripcion, "annotations": ["readOnlyHint": true],
         "inputSchema": ["type": "object", "properties": h.parametros, "additionalProperties": false]]
    }

    private func llamar(_ h: Herramienta, _ argumentos: [String: Any]) -> [String: Any] {
        do {
            let datos = try h.ejecutar(argumentos)
            return ["content": [["type": "text", "text": texto(datos)]], "structuredContent": datos]
        } catch {
            return ["content": [["type": "text", "text": "No se pudo medir: \(error)"]], "isError": true]
        }
    }

    private func falla(_ codigo: Int, _ mensaje: String) -> [String: Any] { ["code": codigo, "message": mensaje] }

    private func texto(_ objeto: Any) -> String {
        guard JSONSerialization.isValidJSONObject(objeto),
              let d = try? JSONSerialization.data(withJSONObject: objeto, options: [.sortedKeys, .withoutEscapingSlashes])
        else { return "{}" }
        return String(decoding: d, as: UTF8.self)
    }
}
