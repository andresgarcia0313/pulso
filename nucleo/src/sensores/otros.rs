//! Sistemas sin sensor propio (el Mac usa su app nativa): sirve para desarrollar y probar.

use super::{GIBI, GIGA, Tics};
use crate::Lectura;
use sysinfo::{Disks, System};

pub struct Sensor {
    sistema: Option<System>,
    tics: Tics,
}

impl Sensor {
    pub fn nuevo() -> Self {
        Self { sistema: System::new().ok(), tics: Tics::default() }
    }

    pub fn tics(&mut self) -> Tics {
        if let Some(sistema) = &mut self.sistema {
            sistema.refresh_cpu_usage();
            self.tics.ocupado += (sistema.global_cpu_usage() * 100.0) as u64;
            self.tics.total += 10_000;
        }
        self.tics
    }

    pub fn disco(&self) -> (f64, f64) {
        let discos = Disks::new_with_refreshed_list();
        let mayor = discos.iter().flat_map(|d| d.iter()).max_by_key(|d| d.total_space());
        mayor.map_or((0.0, 0.0), |d| ((d.total_space() - d.available_space()) as f64 / GIGA, d.total_space() as f64 / GIGA))
    }

    pub fn completar(&mut self, l: &mut Lectura) {
        l.carga_1min = System::load_average().map_or(0.0, |c| c.one);
        let Some(sistema) = &mut self.sistema else { return };
        sistema.refresh_memory();
        l.memoria_total_gb = sistema.total_memory() as f64 / GIBI;
        l.memoria_usada_gb = sistema.used_memory() as f64 / GIBI;
        l.virtual_usada_gb = sistema.used_swap() as f64 / GIBI;
    }
}
