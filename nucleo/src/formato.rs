pub fn proporcion(parte: f64, total: f64) -> f64 {
    if total > 0.0 { parte / total } else { 0.0 }
}

pub fn entero(valor: f64) -> String {
    let valor = if valor.is_finite() { valor.round() } else { 0.0 };
    format!("{}", valor as i64)
}

/// En la barra caben dos cifras; el valor real siempre está en el panel.
pub fn dos_cifras(valor: f64) -> String {
    entero(valor.clamp(0.0, 99.0))
}

/// Coma decimal, como se escribe en Colombia; sin «,0».
pub fn gigas(valor: f64) -> String {
    let texto = format!("{valor:.1}");
    texto.strip_suffix(".0").map_or_else(|| texto.replace('.', ","), str::to_owned)
}
