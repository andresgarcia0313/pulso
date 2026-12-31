#!/usr/bin/env bash
# Desde macOS o Linux deja en dist/windows todo lo que necesita Pulso en un Windows limpio.
set -euo pipefail
raiz="$(cd "$(dirname "$0")/../.." && pwd)"
export HERRAMIENTAS="${HERRAMIENTAS:-$HOME/.local/opt/windows-cruzado}"
herramientas="$HERRAMIENTAS"
qt="$herramientas/Qt/6.12.1/llvm-mingw_64" salida="$raiz/dist/windows/Pulso"
objdump="$herramientas/llvm-mingw/bin/llvm-objdump" sistema="$herramientas/llvm-mingw/x86_64-w64-mingw32/bin"
cd "$raiz"
cmake -S interfaz -B build-windows -G Ninja --toolchain "$raiz/empaque/windows-cruzado.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DQT_HOST_PATH="${QT_LOCAL:-/opt/homebrew}"
cmake --build build-windows -j "${TAREAS:-4}"

rm -rf -- "${salida:?}"
mkdir -p "$salida/qml"
cp build-windows/pulso.exe build-windows/pruebas.exe empaque/windows/instalar.ps1 LICENSE TERCEROS.md VERSION "$salida/"
cp -r terceros/licencias "$salida/"

# Solo los módulos de QML que usan Pulso y LiquidGlass; sin archivos de depuración ni de diseño.
modulo() {
    mkdir -p "$salida/qml/$1"
    find "$qt/qml/$1" -maxdepth 1 -type f ! -name '*.qmltypes' ! -name '*.debug' -exec cp {} "$salida/qml/$1/" \;
}
for m in QtCore QtQml QtQml/Models QtQml/WorkerScript QtQuick QtQuick/Controls QtQuick/Controls/Basic \
         QtQuick/Controls/Basic/impl QtQuick/Controls/impl QtQuick/Effects QtQuick/Layouts QtQuick/Shapes \
         QtQuick/Templates QtQuick/Window; do
    [ -d "$qt/qml/$m" ] && modulo "$m"
done
for plugin in platforms/qwindows platforms/qoffscreen imageformats/qsvg iconengines/qsvgicon styles/qmodernwindowsstyle; do
    mkdir -p "$salida/$(dirname "$plugin")"
    cp "$qt/plugins/$plugin.dll" "$salida/$plugin.dll"
done

# Bibliotecas: las que pide cada pieza, y las que piden esas, hasta que no falte ninguna.
faltan=1
while [ "$faltan" -gt 0 ]; do
    faltan=0
    while read -r dll; do
        [ -e "$salida/$dll" ] && continue
        for origen in "$qt/bin" "$sistema"; do
            if [ -e "$origen/$dll" ]; then
                cp "$origen/$dll" "$salida/"
                faltan=$((faltan + 1))
                break
            fi
        done
    done < <(find "$salida" \( -name '*.dll' -o -name '*.exe' \) -exec "$objdump" -p {} + 2>/dev/null \
             | awk '/DLL Name:/ {print $3}' | sort -u)
done
printf '[Paths]\nPrefix=.\nPlugins=.\nQmlImports=qml\n' > "$salida/qt.conf"

# Las pruebas van aparte: sirven para revisar el paquete en un Windows, no para quien lo usa.
mkdir -p dist/windows
(cd dist/windows && zip -qr -FS "$raiz/dist/Pulso-windows-x64.zip" Pulso -x 'Pulso/pruebas.exe' 'Pulso/platforms/qoffscreen.dll')
if command -v makensis >/dev/null; then
    makensis -V2 -INPUTCHARSET UTF8 "-DVERSION=$(cat VERSION)" "-DORIGEN=$salida" "-DSALIDA=$raiz/dist/Pulso-Instalador.exe" empaque/windows/pulso.nsi
fi
du -sh "$salida" dist/Pulso-*
