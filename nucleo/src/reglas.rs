use crate::formato::{dos_cifras, entero, gigas, proporcion};
use crate::{Estado, Indicador, Lectura, Medida, Presion};

/// Convierte una lectura en las seis medidas. Todos los umbrales viven aquí, iguales a los del Mac.
pub fn medidas(l: &Lectura) -> Vec<Medida> {
    vec![temperatura(l), carga(l), procesador(l), memoria(l), virtual_(l), disco(l)]
}

fn temperatura(l: &Lectura) -> Medida {
    let Some(grados) = l.temperatura_c else {
        return Medida::nueva(Indicador::Temperatura, 0.0, "-".into(), "Sin dato".into(), Estado::Normal);
    };
    let nivel = Estado::segun(grados, 85.0, 98.0);
    let completo = format!("{} °C", entero(grados));
    Medida::nueva(Indicador::Temperatura, (grados - 30.0) / 70.0, dos_cifras(grados), completo, nivel)
}

fn carga(l: &Lectura) -> Medida {
    let por_nucleo = proporcion(l.carga_1min, l.nucleos as f64);
    let completo = format!("{}, ideal hasta {}", entero(l.carga_1min), l.nucleos);
    let nivel = Estado::segun(por_nucleo, 1.2, 2.0);
    Medida::nueva(Indicador::Carga, por_nucleo, dos_cifras(l.carga_1min), completo, nivel)
}

fn procesador(l: &Lectura) -> Medida {
    let por_ciento = l.procesador * 100.0;
    let completo = format!("{} % en uso", entero(por_ciento));
    let nivel = Estado::segun(l.procesador, 0.80, 0.95);
    Medida::nueva(Indicador::Procesador, l.procesador, dos_cifras(por_ciento), completo, nivel)
}

fn memoria(l: &Lectura) -> Medida {
    let parte = proporcion(l.memoria_usada_gb, l.memoria_total_gb);
    let completo = format!("{} de {} GB", gigas(l.memoria_usada_gb), gigas(l.memoria_total_gb));
    let nivel = match l.presion_memoria {
        Presion::Normal => Estado::Normal,
        Presion::Alta => Estado::Alto,
        Presion::Critica => Estado::Critico,
    };
    Medida::nueva(Indicador::Memoria, parte, dos_cifras(parte * 100.0), completo, nivel)
}

fn virtual_(l: &Lectura) -> Medida {
    let parte = proporcion(l.virtual_usada_gb, l.memoria_total_gb);
    let completo = format!("{} GB", gigas(l.virtual_usada_gb));
    let nivel = Estado::segun(parte, 0.5, 1.0);
    Medida::nueva(Indicador::Virtual, parte, dos_cifras(l.virtual_usada_gb), completo, nivel)
}

fn disco(l: &Lectura) -> Medida {
    let parte = proporcion(l.disco_usado_gb, l.disco_total_gb);
    let completo = format!("{} GB libres", entero(l.disco_total_gb - l.disco_usado_gb));
    let nivel = Estado::segun(parte, 0.85, 0.95);
    Medida::nueva(Indicador::Disco, parte, dos_cifras(parte * 100.0), completo, nivel)
}
