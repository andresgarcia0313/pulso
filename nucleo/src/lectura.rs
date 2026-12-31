use serde::Serialize;

/// Qué tan corta está la memoria, según el propio sistema operativo.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize)]
#[serde(rename_all = "lowercase")]
pub enum Presion {
    #[default]
    Normal,
    Alta,
    Critica,
}

/// Datos crudos de un instante. Las cantidades van en gigas; el procesador, de 0 a 1.
#[derive(Clone, Debug, Default, PartialEq, Serialize)]
pub struct Lectura {
    pub temperatura_c: Option<f64>,
    pub carga_1min: f64,
    pub nucleos: usize,
    pub procesador: f64,
    pub memoria_usada_gb: f64,
    pub memoria_total_gb: f64,
    pub presion_memoria: Presion,
    pub virtual_usada_gb: f64,
    pub disco_usado_gb: f64,
    pub disco_total_gb: f64,
}
