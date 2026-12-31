use serde::Serialize;
use std::collections::HashMap;
use std::time::{Duration, Instant};
use sysinfo::{MINIMUM_CPU_UPDATE_INTERVAL, ProcessRefreshKind, ProcessesToUpdate, System};

/// Con una muestra más vieja, un programa que consume ahora saldría casi en cero.
const VIGENCIA: Duration = Duration::from_secs(5);

#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Programa {
    pub nombre: String,
    pub pid: u32,
    /// Parte del procesador completo, en porcentaje.
    pub porcentaje: f64,
}

/// Programas que más procesador usan. Solo se consulta con el panel abierto.
pub struct Programas {
    /// Vacío si el sistema no deja consultar procesos: el panel sale sin la lista.
    sistema: Option<System>,
    nucleos: usize,
    /// Cuándo se tomó la última muestra: el uso se mide entre dos instantes cercanos.
    previa: Option<Instant>,
}

impl Programas {
    pub fn nuevo(nucleos: usize) -> Self {
        Self { sistema: System::new().ok(), nucleos: nucleos.max(1), previa: None }
    }

    pub fn leer(&mut self, maximo: usize) -> Vec<Programa> {
        if self.previa.is_none_or(|p| p.elapsed() > VIGENCIA) {
            self.refrescar();
            std::thread::sleep(MINIMUM_CPU_UPDATE_INTERVAL.max(Duration::from_millis(400)));
        }
        self.refrescar();
        self.previa = Some(Instant::now());
        let vivos = self.sistema.iter().flat_map(|s| s.processes().values()).filter(|p| p.thread_kind().is_none());
        let usos = vivos.map(|p| (nombre(p), p.pid().as_u32(), f64::from(p.cpu_usage())));
        agrupar(usos, self.nucleos, maximo)
    }

    fn refrescar(&mut self) {
        let que = ProcessRefreshKind::nothing().with_cpu().without_tasks();
        if let Some(sistema) = &mut self.sistema {
            sistema.refresh_processes_specifics(ProcessesToUpdate::All, true, que);
        }
    }
}

fn nombre(proceso: &sysinfo::Process) -> String {
    let nombre = proceso.name().to_string_lossy();
    nombre.strip_suffix(".exe").unwrap_or(&nombre).to_owned()
}

/// Suma los procesos del mismo nombre y deja los mayores.
pub fn agrupar(usos: impl Iterator<Item = (String, u32, f64)>, nucleos: usize, maximo: usize) -> Vec<Programa> {
    let mut suma: HashMap<String, (u32, f64)> = HashMap::new();
    // El proceso inactivo de Windows (pid 0) no es un programa.
    for (nombre, pid, uso) in usos.filter(|u| u.1 != 0 && u.2.is_finite()) {
        let total = suma.entry(nombre).or_insert((pid, 0.0));
        total.0 = total.0.min(pid);
        total.1 += uso;
    }
    let mut lista: Vec<Programa> = suma
        .into_iter()
        .map(|(nombre, (pid, uso))| Programa { nombre, pid, porcentaje: (uso / nucleos.max(1) as f64).min(100.0) })
        .collect();
    lista.sort_by(|a, b| b.porcentaje.total_cmp(&a.porcentaje).then_with(|| a.nombre.cmp(&b.nombre)));
    lista.truncate(maximo);
    lista
}
