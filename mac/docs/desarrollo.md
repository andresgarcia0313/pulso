# Pulso

Medidores de rendimiento del Mac en la barra de menús: temperatura, carga, procesador, memoria, memoria virtual y disco.
El arco y su color dicen el estado (verde normal, naranja alto, rojo lleno crítico); el color del icono dice qué mide.

- Compilar y probar: `swift build`, `swift test`
- Instalar o actualizar: `empaque/instalar.sh` (app en `~/Applications`, arranque con `co.andres.pulso` de launchd)
- Frecuencia: cada 1 s con cargador, 2 s a batería, 5 s en modo de bajo consumo; en pausa con la pantalla apagada
- MCP por entrada y salida estándar: `Pulso --mcp`, con `rendimiento_estado` y `rendimiento_programas` (solo lectura)
- Diagnóstico: `Pulso --medir`, `Pulso --costo`, `Pulso --vista-previa CARPETA`
- Primera colocación en la barra: `open Pulso.app --args --colocar` lo muestra angosto para arrastrarlo con Comando

Decisiones: `docs/adr/`.
