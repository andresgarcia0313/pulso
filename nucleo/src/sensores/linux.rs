use super::{GIBI, GIGA, Tics};
use crate::{Lectura, Presion};
use std::{fs, path::PathBuf};

pub struct Sensor {
    termometros: Vec<PathBuf>,
    turno: u32,
}

impl Sensor {
    pub fn nuevo() -> Self {
        Self { termometros: termometros(), turno: 0 }
    }

    pub fn tics(&mut self) -> Tics {
        tics(&leer("/proc/stat"))
    }

    pub fn disco(&self) -> (f64, f64) {
        // La carpeta personal es la que se llena; en muchos equipos es otra partición.
        let carpeta = std::env::var("HOME").unwrap_or_else(|_| "/".into());
        disco(&carpeta).unwrap_or((0.0, 0.0))
    }

    pub fn completar(&mut self, l: &mut Lectura) {
        // El núcleo puede cargar o renumerar los sensores después de arrancar.
        self.turno = (self.turno + 1) % 60;
        if self.turno == 0 {
            self.termometros = termometros();
        }
        let grados = self.termometros.iter().filter_map(|r| fs::read_to_string(r).ok()?.trim().parse::<f64>().ok());
        l.temperatura_c = grados.map(|m| m / 1000.0).filter(|g| (1.0..150.0).contains(g)).reduce(f64::max);
        l.carga_1min = leer("/proc/loadavg").split(' ').next().and_then(|c| c.parse().ok()).unwrap_or(0.0);
        memoria(&leer("/proc/meminfo"), l);
        l.presion_memoria = presion(&leer("/proc/pressure/memory"), l);
    }
}

fn leer(ruta: &str) -> String {
    fs::read_to_string(ruta).unwrap_or_default()
}

/// Sensores del procesador: Intel, AMD y placas ARM. Si no hay, las zonas térmicas del núcleo.
fn termometros() -> Vec<PathBuf> {
    let carpetas = |base: &str| fs::read_dir(base).into_iter().flatten().flatten().map(|e| e.path()).collect::<Vec<_>>();
    let texto = |ruta: PathBuf| fs::read_to_string(ruta).unwrap_or_default().trim().to_owned();
    let mut rutas = Vec::new();
    for chip in carpetas("/sys/class/hwmon") {
        if ["coretemp", "k10temp", "zenpower", "cpu_thermal"].contains(&texto(chip.join("name")).as_str()) {
            let es_dato = |r: &PathBuf| r.file_name().is_some_and(|n| n.to_string_lossy().ends_with("_input"));
            rutas.extend(carpetas(&chip.to_string_lossy()).into_iter().filter(es_dato).filter(|r| {
                r.file_name().is_some_and(|n| n.to_string_lossy().starts_with("temp"))
            }));
        }
    }
    if rutas.is_empty() {
        let zonas = carpetas("/sys/class/thermal").into_iter().filter(|z| z.join("temp").exists());
        rutas.extend(zonas.map(|z| z.join("temp")));
    }
    rutas
}

fn tics(stat: &str) -> Tics {
    let campos: Vec<u64> = stat.lines().next().unwrap_or("").split_whitespace().skip(1).take(8).flat_map(str::parse).collect();
    let total = campos.iter().sum();
    let quieto = campos.get(3).unwrap_or(&0) + campos.get(4).unwrap_or(&0);
    Tics { ocupado: total - quieto, total }
}

fn memoria(meminfo: &str, l: &mut Lectura) {
    let dato = |clave: &str| {
        let linea = meminfo.lines().find_map(|x| x.strip_prefix(clave)?.strip_prefix(':'));
        linea.and_then(|v| v.split_whitespace().next()?.parse::<f64>().ok()).unwrap_or(0.0) * 1024.0 / GIBI
    };
    l.memoria_total_gb = dato("MemTotal");
    l.memoria_usada_gb = l.memoria_total_gb - dato("MemAvailable");
    l.virtual_usada_gb = dato("SwapTotal") - dato("SwapFree");
}

/// Primero lo que sufren los programas (tiempo esperando memoria); después, lo poco que quede libre.
fn presion(psi: &str, l: &Lectura) -> Presion {
    let espera = psi.split_whitespace().find_map(|c| c.strip_prefix("avg10=")?.parse::<f64>().ok()).unwrap_or(0.0);
    let libre = 1.0 - crate::formato::proporcion(l.memoria_usada_gb, l.memoria_total_gb);
    match (espera, libre) {
        (e, f) if e >= 40.0 || f < 0.03 => Presion::Critica,
        (e, f) if e >= 10.0 || f < 0.08 => Presion::Alta,
        _ => Presion::Normal,
    }
}

fn disco(carpeta: &str) -> Option<(f64, f64)> {
    let ruta = std::ffi::CString::new(carpeta).ok()?;
    // SAFETY: `ruta` termina en nulo y `datos` es una estructura propia del tamaño correcto.
    let datos = unsafe {
        let mut datos: libc::statvfs = std::mem::zeroed();
        (libc::statvfs(ruta.as_ptr(), &mut datos) == 0).then_some(datos)
    }?;
    let bloque = datos.f_frsize as f64 / GIGA;
    let usado = (datos.f_blocks - datos.f_bfree) as f64 * bloque;
    Some((usado, usado + datos.f_bavail as f64 * bloque)) // como `df`: sin lo reservado para el sistema
}

#[cfg(test)]
#[path = "linux_pruebas.rs"]
mod pruebas;
