//! Iconos y colores, iguales en todas las pantallas. Dibujos propios sobre una cuadrícula de 16;
//! `COLOR` se cambia al pintar. Ningún icono usa verde, naranja ni rojo: quedan para el estado.

use serde_json::{Value, json};

const TEMPERATURA: &str = "<path d='M8 1.4a2.1 2.1 0 0 0-2.1 2.1v5.3a3.8 3.8 0 1 0 4.2 0V3.5A2.1 2.1 0 0 0 8 1.4z' fill='none' stroke='COLOR' stroke-width='1.5'/><path d='M8 5v6' stroke='COLOR' stroke-width='1.7' stroke-linecap='round'/><circle cx='8' cy='11.8' r='2.1' fill='COLOR'/>";
const CARGA: &str = "<path d='M3.2 1.6h9.6M3.2 14.4h9.6' stroke='COLOR' stroke-width='1.7' stroke-linecap='round'/><path d='M4.4 2.4h7.2v2C11.6 6 8.8 7.2 8.8 8s2.8 2 2.8 3.600v2H4.400v-2C4.4 10 7.2 8.8 7.2 8S4.4 6 4.4 4.400z' fill='COLOR'/>";
const PROCESADOR: &str = "<path d='M6 1v14M10 1v14M1 6h14M1 10h14' stroke='COLOR' stroke-width='1.4' stroke-linecap='round'/><rect x='3.2' y='3.2' width='9.6' height='9.6' rx='1.8' fill='COLOR'/>";
const MEMORIA: &str = "<path d='M3.5 11v3M6.5 11v3M9.5 11v3M12.5 11v3' stroke='COLOR' stroke-width='1.5' stroke-linecap='round'/><rect x='1' y='3.5' width='14' height='7.5' rx='1.5' fill='COLOR'/>";
const VIRTUAL: &str = "<path d='M2 5.200h11M10 2l3.2 3.200L10 8.400M14 10.800H3M6 7.600l-3.2 3.200L6 14' fill='none' stroke='COLOR' stroke-width='1.7' stroke-linecap='round' stroke-linejoin='round'/>";
const DISCO: &str = "<path fill-rule='evenodd' d='M3.5 3h9L15 9v2.500A1.5 1.5 0 0 1 13.5 13h-11A1.5 1.5 0 0 1 1 11.500V9zM4.6 4.600L3 8.600h10l-1.6-4zM11.8 11.700a.9.9 0 1 0 0-1.8.9.9 0 0 0 0 1.800z' fill='COLOR'/>";

pub fn estilo() -> Value {
    json!({
        "iconos": {
            "temperatura": icono(TEMPERATURA, "#B0257F", "#FFA3E0"),
            "carga": icono(CARGA, "#6B3FC9", "#D3C2FF"),
            "procesador": icono(PROCESADOR, "#00708F", "#7DEBFF"),
            "memoria": icono(MEMORIA, "#7A6200", "#FFF176"),
            "virtual": icono(VIRTUAL, "#2459C4", "#B5D4FF"),
            "disco": icono(DISCO, "#55606B", "#FFFFFF"),
        },
        "niveles": {
            "Normal": {"claro": "#1E8E3E", "oscuro": "#4BE373"},
            "Alto": {"claro": "#A34700", "oscuro": "#FFB84D"},
            "Crítico": {"claro": "#C9000F", "oscuro": "#FF7A70"},
        },
        "disco_critico": "#C9000F",
    })
}

fn icono(trazos: &str, claro: &str, oscuro: &str) -> Value {
    let svg = format!("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16'>{trazos}</svg>");
    json!({"svg": svg, "claro": claro, "oscuro": oscuro})
}
