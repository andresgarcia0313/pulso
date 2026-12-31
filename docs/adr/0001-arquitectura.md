# 0001. Un núcleo en Rust y una interfaz en Qt con tres formas de mostrarse

Fecha: 2026-12-29. Estado: aceptada.

## Contexto

Pulso existe en el Mac y se quiere igual en Windows 11 y KDE Plasma, con Qt, LiquidGlass y Rust, compatible y estable.
Una bandeja solo admite un icono cuadrado por programa, y Windows esconde los nuevos: ahí no caben seis medidores.

## Decisión

- El núcleo en Rust mide, interpreta y entrega también iconos y colores; se enlaza como biblioteca estática por una
  interfaz C pequeña que intercambia JSON. Así las reglas y los colores salen de un solo sitio.
- Plasma: un elemento de panel propio pinta los medidores y pide los datos por D-Bus. No se carga LiquidGlass dentro de
  `plasmashell`: exige Qt 6.12 y un fallo tumbaría el escritorio. El detalle es una ventana aparte de Pulso.
- Windows: una ventana transparente flota sobre la barra de tareas, junto a la bandeja, más un icono fijo.
- Pulso solo mide cuando alguien pregunta o mira, y suelta el motor gráfico un minuto después de cerrar el detalle.

## Alternativas descartadas

- `cxx-qt`: útil para modelos grandes; aquí son dos textos JSON y añadía una dependencia de compilación.
- Meter la franja dentro de `Shell_TrayWnd` con `SetParent`: comparte la cola de entrada con el explorador, y si Pulso
  se traba, la barra también.
- Un icono de bandeja por medidor: seis iconos de 16 píxeles, ilegibles y con orden cambiante.
- Widgets de Windows 11: viven en un panel aparte, no están siempre a la vista.

## Consecuencias

- Dos dibujos del medidor: QML (panel y Plasma) y QPainter (franja y bandeja), con las mismas proporciones.
- Windows no publica la carga: se calcula como media de un minuto de lo que se ejecuta más lo que espera turno.
- La temperatura en Windows sale del contador de zonas térmicas; si el equipo no lo tiene, dice «Sin dato».
