#!/bin/bash
# Prueba, compila y deja en dist/ el paquete del Mac.
set -euo pipefail
aqui=$(cd "$(dirname "$0")" && pwd)
raiz=$(cd "$aqui/../.." && pwd)
salida=$raiz/dist/mac/Pulso
(cd "$raiz/mac" && swift test)
rm -rf -- "${salida:?}"
mkdir -p "$salida"
"$aqui/armar.sh" "$salida"
cp "$aqui/instalar.sh" "$aqui/co.andres.pulso.plist" "$raiz/LICENSE" "$salida/"
tar -czf "$raiz/dist/Pulso-mac.tar.gz" -C "$raiz/dist/mac" Pulso
du -sh "$raiz/dist/Pulso-mac.tar.gz"
