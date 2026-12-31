//! Núcleo de Pulso: mide, interpreta y responde. No sabe nada de ventanas.

mod energia;
mod estilo;
mod formato;
mod interfaz_c;
mod lectura;
mod mcp;
mod medida;
mod programas;
mod reglas;
pub mod sensores;
mod veredicto;

pub use energia::intervalo_ms;
pub use estilo::estilo;
pub use lectura::{Lectura, Presion};
pub use mcp::{atender, responder};
pub use medida::{Estado, Indicador, Medida};
pub use programas::{Programa, Programas, agrupar};
pub use reglas::medidas;
pub use veredicto::{Informe, Veredicto};
