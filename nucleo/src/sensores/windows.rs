use super::{GIBI, GIGA, Tics};
use crate::{Lectura, Presion};
use std::time::Instant;
use windows_sys::Win32::Foundation::FILETIME;
use windows_sys::Win32::Storage::FileSystem::GetDiskFreeSpaceExW;
use windows_sys::Win32::System::ProcessStatus::{ENUM_PAGE_FILE_INFORMATION, EnumPageFilesW};
use windows_sys::Win32::System::SystemInformation::{GetSystemInfo, GlobalMemoryStatusEx, MEMORYSTATUSEX, SYSTEM_INFO};
use windows_sys::Win32::System::Threading::GetSystemTimes;

#[path = "contadores.rs"]
mod contadores;
use contadores::Contadores;

pub struct Sensor {
    contadores: Option<Contadores>,
    carga: Carga,
    ultimos: (Tics, f64),
    pagina: f64,
}

impl Sensor {
    pub fn nuevo() -> Self {
        // SAFETY: la función solo llena la estructura que recibe.
        let pagina = unsafe {
            let mut info: SYSTEM_INFO = std::mem::zeroed();
            GetSystemInfo(&mut info);
            f64::from(info.dwPageSize)
        };
        Self { contadores: Contadores::abrir(), carga: Carga::default(), ultimos: (Tics::default(), 0.0), pagina }
    }

    pub fn tics(&mut self) -> Tics {
        let ahora = tics().unwrap_or(self.ultimos.0);
        let total = ahora.total.saturating_sub(self.ultimos.0.total) as f64;
        let uso = crate::formato::proporcion(ahora.ocupado.saturating_sub(self.ultimos.0.ocupado) as f64, total);
        self.ultimos = (ahora, uso);
        ahora
    }

    pub fn disco(&self) -> (f64, f64) {
        let (mut libre, mut total) = (0u64, 0u64);
        let unidad: Vec<u16> = std::env::var("SystemDrive").unwrap_or_else(|_| "C:".into()).encode_utf16().chain([92, 0]).collect();
        // SAFETY: la ruta termina en nulo y los dos destinos viven durante la llamada.
        let bien = unsafe { GetDiskFreeSpaceExW(unidad.as_ptr(), &mut libre, &mut total, std::ptr::null_mut()) };
        if bien == 0 { (0.0, 0.0) } else { (total.saturating_sub(libre) as f64 / GIGA, total as f64 / GIGA) }
    }

    pub fn completar(&mut self, l: &mut Lectura) {
        let leidos = self.contadores.as_mut().and_then(Contadores::leer).unwrap_or_default();
        l.temperatura_c = leidos.kelvin.map(|k| k - 273.15).filter(|g| (1.0..150.0).contains(g));
        l.carga_1min = self.carga.anotar(leidos.cola + self.ultimos.1 * l.nucleos as f64);
        memoria(l);
        l.virtual_usada_gb = paginas_en_disco() * self.pagina / GIBI;
    }
}

/// Windows no lleva la carga de Linux y macOS: se calcula igual, como media de un minuto de lo que
/// se está ejecutando más lo que espera turno.
#[derive(Default)]
struct Carga(Option<(Instant, f64)>);

impl Carga {
    fn anotar(&mut self, ahora: f64) -> f64 {
        let valor = self.0.map_or(ahora, |(cuando, antes)| {
            let peso = (-cuando.elapsed().as_secs_f64() / 60.0).exp();
            antes * peso + ahora * (1.0 - peso)
        });
        self.0 = Some((Instant::now(), valor));
        valor
    }
}

fn tics() -> Option<Tics> {
    let nulo = FILETIME { dwLowDateTime: 0, dwHighDateTime: 0 };
    let (mut quieto, mut nucleo, mut usuario) = (nulo, nulo, nulo);
    // SAFETY: los tres destinos viven durante la llamada.
    if unsafe { GetSystemTimes(&mut quieto, &mut nucleo, &mut usuario) } == 0 {
        return None;
    }
    let n = |t: FILETIME| u64::from(t.dwHighDateTime) << 32 | u64::from(t.dwLowDateTime);
    let total = n(nucleo) + n(usuario); // el tiempo de núcleo ya incluye el quieto
    Some(Tics { ocupado: total.saturating_sub(n(quieto)), total })
}

fn memoria(l: &mut Lectura) {
    // SAFETY: la estructura declara su tamaño, como pide la función.
    let datos = unsafe {
        let mut datos: MEMORYSTATUSEX = std::mem::zeroed();
        datos.dwLength = size_of::<MEMORYSTATUSEX>() as u32;
        GlobalMemoryStatusEx(&mut datos);
        datos
    };
    let (total, libre) = (datos.ullTotalPhys as f64 / GIBI, datos.ullAvailPhys as f64 / GIBI);
    l.memoria_total_gb = total;
    l.memoria_usada_gb = total - libre;
    l.presion_memoria = match crate::formato::proporcion(libre, total) {
        f if f < 0.05 => Presion::Critica,
        f if f < 0.10 => Presion::Alta,
        _ => Presion::Normal,
    };
}

fn paginas_en_disco() -> f64 {
    unsafe extern "system" fn sumar(suma: *mut core::ffi::c_void, dato: *mut ENUM_PAGE_FILE_INFORMATION, _: *const u16) -> i32 {
        // SAFETY: `suma` es el contador de abajo y `dato` lo entrega Windows para esta llamada.
        unsafe { *suma.cast::<usize>() += (*dato).TotalInUse };
        1
    }
    let mut suma = 0usize;
    // SAFETY: `suma` vive durante toda la enumeración, que es síncrona.
    unsafe { EnumPageFilesW(Some(sumar), (&raw mut suma).cast()) };
    suma as f64
}
