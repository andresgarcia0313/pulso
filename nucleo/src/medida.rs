use serde::Serialize;

#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize)]
#[serde(rename_all = "lowercase")]
pub enum Indicador {
    Temperatura,
    Carga,
    Procesador,
    Memoria,
    Virtual,
    Disco,
}

impl Indicador {
    pub fn nombre(self) -> &'static str {
        match self {
            Self::Temperatura => "Temperatura",
            Self::Carga => "Carga",
            Self::Procesador => "Procesador",
            Self::Memoria => "Memoria",
            Self::Virtual => "Memoria virtual",
            Self::Disco => "Disco",
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord, Serialize)]
pub enum Estado {
    Normal,
    Alto,
    #[serde(rename = "Crítico")]
    Critico,
}

impl Estado {
    /// `valor` pasa a alto y a crítico al alcanzar cada umbral.
    pub fn segun(valor: f64, alto: f64, critico: f64) -> Self {
        if valor >= critico {
            Self::Critico
        } else if valor >= alto {
            Self::Alto
        } else {
            Self::Normal
        }
    }
}

/// Lo que se dibuja: ya interpretado, sin unidades crudas.
#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Medida {
    pub id: Indicador,
    pub nombre: &'static str,
    pub fraccion: f64,
    pub corto: String,
    pub completo: String,
    pub nivel: Estado,
}

impl Medida {
    pub fn nueva(id: Indicador, fraccion: f64, corto: String, completo: String, nivel: Estado) -> Self {
        let fraccion = if fraccion.is_finite() { fraccion.clamp(0.0, 1.0) } else { 0.0 };
        Self { id, nombre: id.nombre(), fraccion, corto, completo, nivel }
    }
}
