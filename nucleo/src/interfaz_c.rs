//! Puerta para la interfaz en Qt. Los textos son JSON en UTF-8 y se devuelven con `pulso_soltar`.

use crate::{Informe, Programas, sensores::Muestreador, sensores::nucleos};
use serde::Serialize;
use std::ffi::{CString, c_char};
use std::panic::{AssertUnwindSafe, catch_unwind};

pub struct Pulso {
    muestreador: Muestreador,
    programas: Programas,
}

fn texto(dato: impl Serialize) -> *mut c_char {
    let json = serde_json::to_string(&dato).unwrap_or_default();
    CString::new(json).unwrap_or_default().into_raw()
}

/// Un fallo del núcleo nunca debe cruzar hacia C++: se convierte en nulo.
fn a_salvo<T>(tarea: impl FnOnce() -> *mut T) -> *mut T {
    catch_unwind(AssertUnwindSafe(tarea)).unwrap_or(std::ptr::null_mut())
}

#[unsafe(no_mangle)]
pub extern "C" fn pulso_crear() -> *mut Pulso {
    a_salvo(|| {
        Box::into_raw(Box::new(Pulso { muestreador: Muestreador::default(), programas: Programas::nuevo(nucleos()) }))
    })
}

/// # Safety
/// `pulso` viene de `pulso_crear`, sigue vivo y no se usa a la vez desde otro hilo.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn pulso_leer(pulso: *mut Pulso) -> *mut c_char {
    // SAFETY: lo garantiza quien llama.
    let Some(pulso) = (unsafe { pulso.as_mut() }) else { return std::ptr::null_mut() };
    a_salvo(|| texto(Informe::from(pulso.muestreador.leer())))
}

/// # Safety
/// Igual que `pulso_leer`. La primera vez tarda medio segundo: compara dos instantes.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn pulso_programas(pulso: *mut Pulso, maximo: u32) -> *mut c_char {
    // SAFETY: lo garantiza quien llama.
    let Some(pulso) = (unsafe { pulso.as_mut() }) else { return std::ptr::null_mut() };
    a_salvo(|| texto(pulso.programas.leer(maximo as usize)))
}

/// Iconos y colores. No cambia mientras el programa vive.
#[unsafe(no_mangle)]
pub extern "C" fn pulso_estilo() -> *mut c_char {
    a_salvo(|| texto(crate::estilo()))
}

/// Cada cuánto conviene leer, según la fuente de energía.
#[unsafe(no_mangle)]
pub extern "C" fn pulso_intervalo_ms() -> u32 {
    catch_unwind(crate::intervalo_ms).unwrap_or(2000)
}

/// # Safety
/// `dato` viene de una función de este archivo y se suelta una sola vez.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn pulso_soltar(dato: *mut c_char) {
    if !dato.is_null() {
        // SAFETY: lo garantiza quien llama.
        drop(unsafe { CString::from_raw(dato) });
    }
}

/// # Safety
/// `pulso` viene de `pulso_crear` y no se vuelve a usar.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn pulso_destruir(pulso: *mut Pulso) {
    if !pulso.is_null() {
        // SAFETY: lo garantiza quien llama.
        drop(unsafe { Box::from_raw(pulso) });
    }
}

/// Atiende MCP hasta que se cierre la entrada. Devuelve 0 si terminó bien.
#[unsafe(no_mangle)]
pub extern "C" fn pulso_mcp() -> i32 {
    let servir = || crate::atender(std::io::stdin().lock(), std::io::stdout().lock());
    i32::from(!matches!(catch_unwind(servir), Ok(Ok(()))))
}
