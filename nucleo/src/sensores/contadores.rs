//! Contadores de rendimiento de Windows: cola del procesador y temperatura, sin administrador.

use windows_sys::Win32::System::Performance::{
    PDH_CSTATUS_NEW_DATA, PDH_CSTATUS_VALID_DATA, PDH_FMT_COUNTERVALUE, PDH_FMT_COUNTERVALUE_ITEM_W, PDH_FMT_DOUBLE, PDH_HCOUNTER, PDH_HQUERY, PDH_MORE_DATA,
    PdhAddEnglishCounterW, PdhCloseQuery, PdhCollectQueryData, PdhGetFormattedCounterArrayW,
    PdhGetFormattedCounterValue, PdhOpenQueryW,
};

#[derive(Default)]
pub struct Leidos {
    pub cola: f64,
    pub kelvin: Option<f64>,
}

pub struct Contadores {
    consulta: PDH_HQUERY,
    cola: PDH_HCOUNTER,
    zonas: Option<PDH_HCOUNTER>,
}

impl Contadores {
    pub fn abrir() -> Option<Self> {
        let mut consulta = std::ptr::null_mut();
        // SAFETY: el destino vive durante la llamada; se cierra en `Drop`.
        if unsafe { PdhOpenQueryW(std::ptr::null(), 0, &mut consulta) } != 0 {
            return None;
        }
        let mut nuevo = Self { consulta, cola: std::ptr::null_mut(), zonas: None };
        nuevo.cola = nuevo.agregar(r"\System\Processor Queue Length")?;
        // Muchos equipos no tienen este contador: la temperatura queda sin dato y lo demás sigue.
        nuevo.zonas = nuevo.agregar(r"\Thermal Zone Information(*)\High Precision Temperature");
        Some(nuevo)
    }

    fn agregar(&self, ruta: &str) -> Option<PDH_HCOUNTER> {
        let ruta: Vec<u16> = ruta.encode_utf16().chain([0]).collect();
        let mut contador = std::ptr::null_mut();
        // SAFETY: la ruta termina en nulo y la consulta está abierta.
        (unsafe { PdhAddEnglishCounterW(self.consulta, ruta.as_ptr(), 0, &mut contador) } == 0).then_some(contador)
    }

    pub fn leer(&mut self) -> Option<Leidos> {
        // SAFETY: consulta y contadores siguen abiertos hasta `Drop`; el destino vive durante la llamada.
        let cola = unsafe {
            if PdhCollectQueryData(self.consulta) != 0 {
                return None;
            }
            let mut dato: PDH_FMT_COUNTERVALUE = std::mem::zeroed();
            let bien = PdhGetFormattedCounterValue(self.cola, PDH_FMT_DOUBLE, std::ptr::null_mut(), &mut dato) == 0;
            if bien && valido(dato.CStatus) { dato.Anonymous.doubleValue } else { 0.0 }
        };
        Some(Leidos { cola, kelvin: self.zonas.and_then(mas_caliente) })
    }
}

/// Dato vigente o recién llegado.
fn valido(estado: u32) -> bool {
    matches!(estado, PDH_CSTATUS_VALID_DATA | PDH_CSTATUS_NEW_DATA)
}

/// La zona más caliente. El contador viene en décimas de kelvin.
fn mas_caliente(zonas: PDH_HCOUNTER) -> Option<f64> {
    let (mut bytes, mut cuantos) = (0u32, 0u32);
    // SAFETY: primero se pide el tamaño; el arreglo se reserva alineado y con ese tamaño como mínimo.
    unsafe {
        let pide = PdhGetFormattedCounterArrayW(zonas, PDH_FMT_DOUBLE, &mut bytes, &mut cuantos, std::ptr::null_mut());
        if pide != PDH_MORE_DATA {
            return None;
        }
        let tam = size_of::<PDH_FMT_COUNTERVALUE_ITEM_W>();
        let mut lista: Vec<PDH_FMT_COUNTERVALUE_ITEM_W> = Vec::with_capacity((bytes as usize).div_ceil(tam));
        if PdhGetFormattedCounterArrayW(zonas, PDH_FMT_DOUBLE, &mut bytes, &mut cuantos, lista.as_mut_ptr()) != 0 {
            return None;
        }
        lista.set_len((cuantos as usize).min(lista.capacity()));
        let validos = lista.iter().filter(|z| valido(z.FmtValue.CStatus)).map(|z| z.FmtValue.Anonymous.doubleValue / 10.0);
        validos.reduce(f64::max)
    }
}

impl Drop for Contadores {
    fn drop(&mut self) {
        // SAFETY: la consulta se abrió en `abrir` y solo se cierra aquí.
        unsafe { PdhCloseQuery(self.consulta) };
    }
}
