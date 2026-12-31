#!/bin/bash
# Compila Pulso y arma Pulso.app en la carpeta indicada. No instala ni arranca nada.
set -euo pipefail
destino=${1:?uso: armar.sh CARPETA}
cd "$(dirname "$0")/.."
swift build -c release >&2
app=$destino/Pulso.app
mkdir -p "$app/Contents/MacOS"
cp empaque/Info.plist "$app/Contents/Info.plist"
cp "$(swift build -c release --show-bin-path)/Pulso" "$app/Contents/MacOS/Pulso.nuevo"
mv -f "$app/Contents/MacOS/Pulso.nuevo" "$app/Contents/MacOS/Pulso"
codesign --force --sign - "$app" >&2
echo "$app"
