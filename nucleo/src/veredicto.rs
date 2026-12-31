use crate::{Estado, Lectura, Medida, medidas};
use serde::Serialize;

/// Respuesta en una frase a «¿cómo está el equipo?».
#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Veredicto {
    pub veredicto: &'static str,
    pub detalle: String,
    pub nivel: Estado,
}

impl Veredicto {
    pub fn de(medidas: &[Medida]) -> Self {
        let nivel = medidas.iter().map(|m| m.nivel).max().unwrap_or(Estado::Normal);
        let veredicto = match nivel {
            Estado::Normal => "Todo en orden",
            Estado::Alto => "Trabajando fuerte",
            Estado::Critico => "Sobrecargado",
        };
        let detalle = if nivel == Estado::Normal {
            "El equipo tiene capacidad de sobra.".to_owned()
        } else {
            let culpables: Vec<_> = medidas.iter().filter(|m| m.nivel == nivel).map(|m| m.nombre).collect();
            format!("{} en nivel alto.", lista(&culpables))
        };
        Self { veredicto, detalle, nivel }
    }
}

fn lista(nombres: &[&str]) -> String {
    let mut textos: Vec<String> = nombres.iter().map(|n| n.to_lowercase()).collect();
    if let Some(primero) = nombres.first() {
        textos[0] = (*primero).to_owned();
    }
    match textos.split_last() {
        Some((ultimo, resto)) if !resto.is_empty() => format!("{} y {ultimo}", resto.join(", ")),
        Some((unico, _)) => unico.clone(),
        None => String::new(),
    }
}

/// Todo lo que necesita la interfaz o un cliente MCP, de una sola vez.
#[derive(Clone, Debug, Serialize)]
pub struct Informe {
    #[serde(flatten)]
    pub veredicto: Veredicto,
    pub medidas: Vec<Medida>,
    pub crudo: Lectura,
}

impl From<Lectura> for Informe {
    fn from(crudo: Lectura) -> Self {
        let medidas = medidas(&crudo);
        Self { veredicto: Veredicto::de(&medidas), medidas, crudo }
    }
}
