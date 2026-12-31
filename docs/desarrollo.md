# Para quien quiera meterle mano

| Carpeta | Qué hay |
|---|---|
| `nucleo/` | Rust: sensores, reglas, veredicto, iconos y servidor MCP. Sin interfaz |
| `interfaz/` | Qt 6.12 y QML: panel de detalle, bandeja y franja de la barra de Windows |
| `kde/plasmoide/` | Elemento del panel de Plasma. Pide los datos a Pulso por D-Bus |
| `mac/` | La versión del Mac, en Swift y sin dependencias |
| `empaque/` | Paquetes e instaladores de Windows y Linux |
| `terceros/` | LiquidGlass y las licencias de lo que se distribuye |

## Armar los paquetes

| Sistema | Orden | Necesita |
|---|---|---|
| Mac | `mac/empaque/empacar.sh` | Xcode 26 o posterior |
| Linux | `QT=<carpeta de Qt 6.12> empaque/linux/armar.sh` | clang, cmake, ninja, Rust y Qt 6.12 con `qtshadertools` |
| Windows | `empaque/windows/armar.sh`, desde Mac o Linux | llvm-mingw, Qt 6.12.1 `win64_llvm_mingw`, Rust y, para el `.exe`, NSIS |

Cada orden deja su paquete en `dist/`; las de Mac y Linux corren antes las pruebas. La receta completa y probada, con
versiones exactas, está en `.github/workflows/publicar.yml`.

## Probar

- `cargo test` para el núcleo y `swift test` dentro de `mac/`.
- `build/pruebas -platform offscreen` para la interfaz. Con `PULSO_FOTOS=<carpeta>` guarda imágenes.

## Conectarlo a otra herramienta

`pulso --mcp` responde por entrada y salida estándar con el protocolo MCP (una forma común de que un asistente consulte
programas). Ofrece `rendimiento_estado` y `rendimiento_programas`, solo de lectura.

El porqué de cada decisión está en `docs/adr/` y `mac/docs/adr/`.
