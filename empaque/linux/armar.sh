#!/usr/bin/env bash
# Compila, prueba y deja en dist/ el paquete de Linux, con su propio Qt adentro.
#   QT=<carpeta de Qt 6.12> armar.sh
set -euo pipefail
raiz="$(cd "$(dirname "$0")/../.." && pwd)"
qt="${QT:-$HOME/Qt/6.12.0/gcc_64}" salida="$raiz/dist/linux/Pulso"
export PATH="$HOME/.cargo/bin:$PATH"
cd "$raiz"

CC=clang CXX=clang++ cmake -S interfaz -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$qt" \
    -DCMAKE_SKIP_BUILD_RPATH=ON -DCMAKE_EXE_LINKER_FLAGS='-Wl,-rpath,$ORIGIN/../lib'   # busca Qt en su propio paquete
nice -n 10 cmake --build build -j "${TAREAS:-4}"
CARGO_TARGET_DIR=build/rust nice -n 10 cargo test --release --locked -p pulso-nucleo
LD_LIBRARY_PATH="$qt/lib" QT_QPA_PLATFORM=offscreen build/pruebas

rm -rf -- "${salida:?}"
mkdir -p "$salida"/{bin,lib,plugins,qml,datos}
cp build/pulso "$salida/bin/"
printf '[Paths]\nPrefix=..\nPlugins=plugins\nQmlImports=qml\n' > "$salida/bin/qt.conf"

# Solo los módulos de QML y complementos que se usan, en el mismo lugar que tienen dentro de Qt.
for m in QtCore QtQml QtQml/Models QtQml/WorkerScript QtQuick QtQuick/Controls QtQuick/Controls/Basic \
         QtQuick/Controls/Basic/impl QtQuick/Controls/impl QtQuick/Effects QtQuick/Layouts QtQuick/Shapes \
         QtQuick/Templates QtQuick/Window; do
    [ -d "$qt/qml/$m" ] || continue
    mkdir -p "$salida/qml/$m"
    find "$qt/qml/$m" -maxdepth 1 -type f ! -name '*.qmltypes' ! -name '*.debug' -exec cp {} "$salida/qml/$m/" \;
done
for p in platforms/libqwayland platforms/libqxcb platforms/libqoffscreen imageformats/libqsvg iconengines/libqsvgicon \
         wayland-shell-integration/libxdg-shell wayland-graphics-integration-client/libqt-plugin-wayland-egl \
         xcbglintegrations/libqxcb-egl-integration xcbglintegrations/libqxcb-glx-integration \
         platforminputcontexts/libcomposeplatforminputcontextplugin; do
    [ -e "$qt/plugins/$p.so" ] || { echo "falta el complemento $p" >&2; exit 1; }
    install -D "$qt/plugins/$p.so" "$salida/plugins/$p.so"
done

# Las bibliotecas de Qt que piden esas piezas; las demás son las del sistema.
find "$salida" -type f \( -name '*.so' -o -name pulso \) -exec env LD_LIBRARY_PATH="$qt/lib" ldd {} \; \
    | awk -v qt="$qt/lib/" 'index($3, qt) == 1 {print $3}' | sort -u | while read -r lib; do cp -L "$lib" "$salida/lib/"; done

cp -r empaque/linux/instalar.sh LICENSE TERCEROS.md terceros/licencias "$salida/"
cp empaque/co.andres.Pulso.svg empaque/linux/co.andres.Pulso.desktop empaque/linux/co.andres.Pulso.service \
    empaque/linux/pulso.service "$salida/datos/"
cp -r kde/plasmoide "$salida/datos/"
cp interfaz/qml/Medidor.qml "$salida/datos/plasmoide/contents/ui/"   # el panel usa el mismo medidor que la ventana

# Prueba del paquete, no de la compilación: que arranque sin el Qt con el que se hizo.
if env -u LD_LIBRARY_PATH ldd "$salida/bin/pulso" | grep -E "not found|$qt"; then
    echo "el paquete todavía depende de algo de afuera" >&2
    exit 1
fi
tar -czf dist/Pulso-linux-x86_64.tar.gz -C dist/linux Pulso
du -sh "$salida" dist/Pulso-linux-x86_64.tar.gz
