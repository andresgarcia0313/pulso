# Lo que Pulso usa de otras personas

Pulso es libre con licencia MIT. Estas son las piezas ajenas que lleva adentro, con agradecimiento a quienes las hacen:

| Pieza | Para qué | Licencia | Código |
|---|---|---|---|
| Qt 6.12 (Windows y Linux) | Ventanas y dibujo | LGPL 3.0 | [download.qt.io](https://download.qt.io/official_releases/qt/6.12/) |
| ICU (Linux) | Textos y formatos, viene con Qt | Unicode 3.0 | [unicode-org/icu](https://github.com/unicode-org/icu) |
| libc++ y libunwind (Windows) | Base de C++ | Apache 2.0 con excepción LLVM | [llvm-project](https://github.com/llvm/llvm-project) |
| sysinfo, serde, serde_json, libc, windows-sys | Lecturas del sistema y datos | MIT o Apache 2.0 | [crates.io](https://crates.io) |
| LiquidGlass | Aspecto de vidrio del panel | MIT | [`terceros/LiquidGlass`](terceros/LiquidGlass) |

Qt va como bibliotecas aparte y sin cambios: se pueden reemplazar por otra compilación de la misma versión en la carpeta
donde quedó Pulso. Los textos de las licencias están en [`terceros/licencias`](terceros/licencias)
y también vienen dentro de cada paquete.

La versión del Mac no usa piezas ajenas: solo lo que trae macOS.
