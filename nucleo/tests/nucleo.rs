use pulso_nucleo::{Estado, Indicador, Informe, Lectura, Presion, agrupar, estilo, intervalo_ms, medidas, responder, sensores::*};
use serde_json::{Value, json};

fn lectura() -> Lectura {
    Lectura { temperatura_c: Some(55.0), carga_1min: 3.0, nucleos: 10, procesador: 0.2, memoria_usada_gb: 12.0,
              memoria_total_gb: 24.0, presion_memoria: Presion::Normal, virtual_usada_gb: 1.0,
              disco_usado_gb: 600.0, disco_total_gb: 1000.0 }
}

fn nivel(id: Indicador, l: &Lectura) -> Estado {
    medidas(l).into_iter().find(|m| m.id == id).unwrap().nivel
}

#[test]
fn cada_umbral_cambia_donde_debe() {
    for (carga, esperado) in [(11.9, Estado::Normal), (12.0, Estado::Alto), (19.9, Estado::Alto), (20.0, Estado::Critico)] {
        assert_eq!(nivel(Indicador::Carga, &Lectura { carga_1min: carga, ..lectura() }), esperado);
    }
    assert_eq!(nivel(Indicador::Procesador, &Lectura { procesador: 0.95, ..lectura() }), Estado::Critico);
    assert_eq!(nivel(Indicador::Temperatura, &Lectura { temperatura_c: Some(85.0), ..lectura() }), Estado::Alto);
    assert_eq!(nivel(Indicador::Virtual, &Lectura { virtual_usada_gb: 24.0, ..lectura() }), Estado::Critico);
    assert_eq!(nivel(Indicador::Disco, &Lectura { disco_usado_gb: 850.0, ..lectura() }), Estado::Alto);
    assert_eq!(nivel(Indicador::Memoria, &Lectura { memoria_usada_gb: 23.0, ..lectura() }), Estado::Normal);
}

#[test]
fn los_textos_se_leen_como_en_colombia() {
    let l = Lectura { memoria_usada_gb: 19.54, carga_1min: 332.0, temperatura_c: None, ..lectura() };
    let m = medidas(&l);
    assert_eq!((m[0].corto.as_str(), m[0].completo.as_str()), ("-", "Sin dato"));
    assert_eq!((m[1].corto.as_str(), m[1].completo.as_str()), ("99", "332, ideal hasta 10"));
    assert_eq!(m[3].completo, "19,5 de 24 GB");
}

#[test]
fn valores_imposibles_no_rompen_nada() {
    let l = Lectura { procesador: f64::NAN, carga_1min: f64::INFINITY, nucleos: 0, memoria_total_gb: 0.0, ..lectura() };
    assert!(medidas(&l).iter().all(|m| (0.0..=1.0).contains(&m.fraccion)));
}

#[test]
fn el_veredicto_nombra_a_los_culpables() {
    let i = Informe::from(Lectura { carga_1min: 50.0, procesador: 1.0, presion_memoria: Presion::Critica, ..lectura() });
    assert_eq!((i.veredicto.veredicto, i.veredicto.detalle.as_str()),
               ("Sobrecargado", "Carga, procesador y memoria en nivel alto."));
    assert_eq!(Informe::from(lectura()).veredicto.veredicto, "Todo en orden");
}

#[test]
fn el_procesador_se_suaviza_y_aguanta_un_reinicio_del_contador() {
    let mut p = Procesador::default();
    assert_eq!(p.anotar(Tics { ocupado: 0, total: 0 }), 0.0);
    assert_eq!(p.anotar(Tics { ocupado: 50, total: 100 }), 0.5);
    assert_eq!(p.anotar(Tics { ocupado: 10, total: 20 }), 0.5);
    assert_eq!(p.anotar(Tics { ocupado: 0, total: 0 }), 0.0);
}

#[test]
fn agrupa_programas_del_mismo_nombre() {
    let usos = [("a", 9, 50.0), ("b", 2, 100.0), ("a", 3, 70.0), ("Idle", 0, 900.0), ("c", 4, f64::NAN)];
    let r = agrupar(usos.into_iter().map(|(n, p, u)| (n.to_owned(), p, u)), 10, 5);
    assert_eq!(r.iter().map(|p| (p.nombre.as_str(), p.pid)).collect::<Vec<_>>(), [("a", 3), ("b", 2)]);
    assert!((r[0].porcentaje - 12.0).abs() < 1e-9);
}

#[test]
fn la_lectura_real_tiene_valores_posibles() {
    let mut m = Muestreador::default();
    std::thread::sleep(std::time::Duration::from_millis(300));
    let l = m.leer();
    assert!(l.nucleos > 0 && l.memoria_total_gb > 0.5 && l.memoria_usada_gb > 0.0 && l.memoria_usada_gb <= l.memoria_total_gb);
    assert!(l.disco_total_gb > l.disco_usado_gb && l.disco_usado_gb > 0.0 && (0.0..=1.0).contains(&l.procesador), "{l:?}");
}

fn pedir(m: Value) -> Value {
    serde_json::from_str(&responder(&m.to_string()).unwrap()).unwrap()
}

#[test]
fn el_mcp_responde_y_no_se_cae_con_basura() {
    assert_eq!(pedir(json!({"id": 1, "method": "initialize", "params": {"protocolVersion": "2024-11-05"}}))["result"]["protocolVersion"], "2024-11-05");
    assert_eq!(pedir(json!({"id": 2, "method": "tools/list"}))["result"]["tools"].as_array().unwrap().len(), 2);
    let r = pedir(json!({"id": "x", "method": "tools/call", "params": {"name": "rendimiento_estado"}}));
    assert_eq!(r["result"]["structuredContent"]["medidas"].as_array().unwrap().len(), 6);
    assert_eq!(pedir(json!({"id": 3, "method": "tools/call", "params": {"name": "nada"}}))["error"]["code"], -32602);
    assert_eq!(pedir(json!({"id": 4, "method": "otro"}))["error"]["code"], -32601);
    assert!(responder(r#"{"method":"notifications/initialized"}"#).is_none());
    assert!(responder("basura").unwrap().contains("-32700"));
}

#[test]
fn hay_icono_y_color_para_cada_medida_y_nivel() {
    let e = estilo();
    for m in medidas(&lectura()) {
        let icono = &e["iconos"][serde_json::to_value(m.id).unwrap().as_str().unwrap()];
        assert!(icono["svg"].as_str().unwrap().contains("COLOR") && icono["claro"].is_string() && icono["oscuro"].is_string());
        assert!(e["niveles"][serde_json::to_value(m.nivel).unwrap().as_str().unwrap()]["oscuro"].is_string());
    }
    assert!((1000..=2000).contains(&intervalo_ms()));
}
