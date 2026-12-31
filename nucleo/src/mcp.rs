//! Servidor MCP por entrada y salida estándar: un mensaje JSON por línea. Solo lectura.

use crate::{Informe, Programas, sensores::Muestreador, sensores::nucleos};
use serde_json::{Value, json};
use std::io::{BufRead, Write};

pub fn atender(entrada: impl BufRead, mut salida: impl Write) -> std::io::Result<()> {
    for linea in entrada.lines() {
        if let Some(respuesta) = responder(&linea?) {
            writeln!(salida, "{respuesta}")?;
            salida.flush()?;
        }
    }
    Ok(())
}

/// `None` cuando el mensaje es una notificación y no lleva respuesta.
pub fn responder(linea: &str) -> Option<String> {
    let Ok(mensaje) = serde_json::from_str::<Value>(linea) else {
        return Some(error(&Value::Null, -32700, "JSON inválido"));
    };
    let id = mensaje.get("id")?;
    let datos = &mensaje["params"];
    let resultado = match mensaje["method"].as_str().unwrap_or("") {
        "initialize" => json!({
            "protocolVersion": datos["protocolVersion"].as_str().unwrap_or("2025-06-18"),
            "capabilities": {"tools": {}},
            "serverInfo": {"name": "pulso", "version": env!("CARGO_PKG_VERSION")},
        }),
        "ping" => json!({}),
        "tools/list" => json!({"tools": fichas()}),
        "tools/call" => match llamar(datos["name"].as_str().unwrap_or(""), &datos["arguments"]) {
            Some(d) => json!({"content": [{"type": "text", "text": d.to_string()}], "structuredContent": d}),
            None => return Some(error(id, -32602, "Herramienta desconocida")),
        },
        _ => return Some(error(id, -32601, "Método no disponible")),
    };
    Some(json!({"jsonrpc": "2.0", "id": id, "result": resultado}).to_string())
}

fn error(id: &Value, codigo: i32, mensaje: &str) -> String {
    json!({"jsonrpc": "2.0", "id": id, "error": {"code": codigo, "message": mensaje}}).to_string()
}

fn llamar(nombre: &str, argumentos: &Value) -> Option<Value> {
    match nombre {
        "rendimiento_estado" => {
            let mut muestreador = Muestreador::default(); // nuevo en cada llamada: no promedia desde la anterior
            std::thread::sleep(std::time::Duration::from_millis(500));
            serde_json::to_value(Informe::from(muestreador.leer())).ok()
        }
        "rendimiento_programas" => {
            let maximo = argumentos["maximo"].as_u64().unwrap_or(5).clamp(1, 30) as usize;
            Some(json!({"programas": Programas::nuevo(nucleos()).leer(maximo)}))
        }
        _ => None,
    }
}

fn fichas() -> Value {
    let ficha = |nombre: &str, descripcion: &str, parametros: Value| {
        json!({"name": nombre, "description": descripcion, "annotations": {"readOnlyHint": true},
               "inputSchema": {"type": "object", "properties": parametros, "additionalProperties": false}})
    };
    json!([
        ficha("rendimiento_estado",
              "Estado de este equipo ahora: temperatura, carga, procesador, memoria, memoria virtual y disco, \
               cada uno con su valor y nivel (Normal, Alto o Crítico), más un veredicto en una frase.", json!({})),
        ficha("rendimiento_programas",
              "Programas que más procesador usan en este equipo, como porcentaje del total.",
              json!({"maximo": {"type": "integer", "minimum": 1, "maximum": 30, "default": 5}})),
    ])
}
