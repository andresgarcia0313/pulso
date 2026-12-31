/// Con cargador, una lectura por segundo; a batería, una cada dos.
pub fn intervalo_ms() -> u32 {
    if a_bateria() { 2000 } else { 1000 }
}

#[cfg(target_os = "linux")]
fn a_bateria() -> bool {
    let leer = |ruta: std::path::PathBuf| std::fs::read_to_string(ruta).unwrap_or_default().trim().to_owned();
    let fuentes = std::fs::read_dir("/sys/class/power_supply").into_iter().flatten().flatten();
    let red: Vec<bool> = fuentes
        .map(|f| f.path())
        .filter(|f| leer(f.join("type")) == "Mains")
        .map(|f| leer(f.join("online")) == "1")
        .collect();
    !red.is_empty() && !red.contains(&true) // un equipo de mesa no informa cargador
}

#[cfg(windows)]
fn a_bateria() -> bool {
    use windows_sys::Win32::System::Power::{GetSystemPowerStatus, SYSTEM_POWER_STATUS};
    // SAFETY: la función solo llena la estructura que recibe.
    unsafe {
        let mut estado: SYSTEM_POWER_STATUS = std::mem::zeroed();
        GetSystemPowerStatus(&mut estado) != 0 && estado.ACLineStatus == 0
    }
}

#[cfg(not(any(target_os = "linux", windows)))]
fn a_bateria() -> bool {
    false
}
