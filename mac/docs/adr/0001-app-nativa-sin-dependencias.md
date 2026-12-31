# 0001. App nativa sin dependencias

**Contexto.** El indicador de SwiftBar muestra texto; hacían falta las gráficas que ya se usaban en Linux, en poco espacio y con bajo consumo.

**Decisión.** App de Swift con tres capas: `Nucleo` (reglas puras y probadas), `Sensores` (llamadas directas al sistema) y `Pulso` (dibujo y panel). El color significa solo estado; el icono dice qué se mide.

**Alternativas.** Stats: no pone la carga en la barra. SwiftBar con imágenes: lanza procesos cada pocos segundos.

**Consecuencias.** La temperatura usa una interfaz no documentada de macOS: si Apple la cambia, la app muestra «Sin dato» y sigue.
