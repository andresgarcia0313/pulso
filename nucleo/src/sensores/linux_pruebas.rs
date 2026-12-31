use super::*;

#[test]
fn separa_lo_ocupado_de_lo_quieto() {
    assert_eq!(tics("cpu  10 0 20 60 10 0 0 0 5 5\ncpu0 1"), Tics { ocupado: 30, total: 100 });
    assert_eq!(tics(""), Tics::default());
}

#[test]
fn lee_memoria_y_virtual() {
    let mut l = Lectura::default();
    memoria("MemTotal: 16777216 kB\nMemAvailable: 4194304 kB\nSwapTotal: 2097152 kB\nSwapFree: 1048576 kB\n", &mut l);
    assert_eq!((l.memoria_total_gb, l.memoria_usada_gb, l.virtual_usada_gb), (16.0, 12.0, 1.0));
}

#[test]
fn la_presion_mira_la_espera_y_lo_libre() {
    let l = |usada| Lectura { memoria_total_gb: 100.0, memoria_usada_gb: usada, ..Lectura::default() };
    assert_eq!(presion("some avg10=0.00 avg60=0", &l(50.0)), Presion::Normal);
    assert_eq!(presion("some avg10=12.50 avg60=0", &l(50.0)), Presion::Alta);
    assert_eq!(presion("some avg10=41.00 avg60=0", &l(50.0)), Presion::Critica);
    assert_eq!(presion("", &l(94.0)), Presion::Alta);
    assert_eq!(presion("", &l(98.0)), Presion::Critica);
}
