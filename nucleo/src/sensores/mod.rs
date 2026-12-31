//! Lectura del equipo. Cada sistema aporta un `Sensor`; aquí se junta y se suaviza.

#[cfg(target_os = "linux")]
#[path = "linux.rs"]
mod sistema;
#[cfg(windows)]
#[path = "windows.rs"]
mod sistema;
#[cfg(not(any(target_os = "linux", windows)))]
#[path = "otros.rs"]
mod sistema;

use crate::Lectura;
use std::collections::VecDeque;

pub const GIBI: f64 = (1u64 << 30) as f64;
pub const GIGA: f64 = 1e9;

/// Tiempo ocupado y total del procesador desde que arrancó el equipo, en la unidad del sistema.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Tics {
    pub ocupado: u64,
    pub total: u64,
}

/// Uso medio de las últimas lecturas, para que el número no salte.
#[derive(Default)]
pub struct Procesador(VecDeque<Tics>);

impl Procesador {
    const VENTANA: usize = 3;

    pub fn anotar(&mut self, ahora: Tics) -> f64 {
        let uso = self.0.front().map_or(0.0, |antes| {
            let total = ahora.total.saturating_sub(antes.total) as f64;
            let ocupado = ahora.ocupado.saturating_sub(antes.ocupado) as f64;
            crate::formato::proporcion(ocupado, total).clamp(0.0, 1.0)
        });
        self.0.push_back(ahora);
        if self.0.len() > Self::VENTANA {
            self.0.pop_front();
        }
        uso
    }
}

/// Junta todos los sensores. Se usa siempre desde un mismo hilo.
pub struct Muestreador {
    sensor: sistema::Sensor,
    procesador: Procesador,
    disco: (f64, f64),
    turno: u32,
}

impl Default for Muestreador {
    fn default() -> Self {
        let mut sensor = sistema::Sensor::nuevo();
        let mut procesador = Procesador::default();
        procesador.anotar(sensor.tics());
        Self { sensor, procesador, disco: (0.0, 0.0), turno: 0 }
    }
}

impl Muestreador {
    pub fn leer(&mut self) -> Lectura {
        if self.turno == 0 {
            self.disco = self.sensor.disco(); // cambia despacio y consultarlo es caro
        }
        self.turno = (self.turno + 1) % 30;
        let procesador = self.procesador.anotar(self.sensor.tics());
        let mut lectura = Lectura { procesador, nucleos: nucleos(), ..Lectura::default() };
        (lectura.disco_usado_gb, lectura.disco_total_gb) = self.disco;
        self.sensor.completar(&mut lectura);
        lectura
    }
}

pub fn nucleos() -> usize {
    std::thread::available_parallelism().map_or(1, std::num::NonZero::get)
}
