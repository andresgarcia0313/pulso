#!/bin/bash
# Instala Pulso en ~/Applications y lo deja abriendo al iniciar sesión. Sin administrador.
#   instalar.sh [--quitar]
# Usa la Pulso.app que tenga al lado (paquete publicado); si no hay, la compila.
set -euo pipefail
aqui=$(cd "$(dirname "$0")" && pwd)
app=$HOME/Applications/Pulso.app
agente=$HOME/Library/LaunchAgents/co.andres.pulso.plist
servicio=gui/$(id -u)/co.andres.pulso
binario=$app/Contents/MacOS/Pulso

# Los servidores --mcp no se tocan: alguna herramienta puede estar usándolos.
cerrar() {
    launchctl bootout "$servicio" 2>/dev/null || true
    pkill -xf "$binario( --colocar)?" || true
    for _ in 1 2 3 4 5 6; do pgrep -xf "$binario( --colocar)?" >/dev/null || break; sleep 0.5; done
}

# Si ya hay otro programa con el mismo nombre, no se toca.
if [ -e "$app" ] && [ "$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist" 2>/dev/null)" != co.andres.pulso ]; then
    echo "En $app hay algo que no es este Pulso. No se tocó nada." >&2
    exit 1
fi

if [ "${1:-}" = "--quitar" ]; then
    cerrar
    rm -rf -- "${app:?}"
    rm -f -- "${agente:?}"
    echo "Pulso quedó desinstalado."
    exit 0
fi
if [ "$(sw_vers -productVersion | cut -d. -f1)" -lt 15 ]; then
    echo "Pulso necesita macOS 15 o posterior." >&2
    exit 1
fi

mkdir -p "$HOME/Applications" "$HOME/Library/LaunchAgents"
if [ -d "$aqui/Pulso.app" ]; then
    codesign --verify --strict "$aqui/Pulso.app"
    cerrar
    rm -rf -- "${app:?}"
    ditto "$aqui/Pulso.app" "$app"
else
    "$aqui/armar.sh" "$HOME/Applications" >/dev/null
    cerrar
fi
sed "s#__APP__#$app#" "$aqui/co.andres.pulso.plist" > "$agente"
plutil -lint -s "$agente"
for _ in 1 2 3 4 5; do launchctl bootstrap "gui/$(id -u)" "$agente" 2>/dev/null && break; sleep 1; done
sleep 2
launchctl print "$servicio" | grep 'state = running' >/dev/null || { echo "Pulso no quedó corriendo." >&2; exit 1; }
echo "Listo: los seis medidores ya están en tu barra de menús. Un clic abre el detalle."
echo "¿Qué te pareció? Cuéntame: https://github.com/andresgarcia0313/pulso/issues/new/choose"
