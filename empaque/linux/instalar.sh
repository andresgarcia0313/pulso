#!/usr/bin/env bash
# Instala Pulso para el usuario actual, desde la carpeta del paquete. Sin administrador.
#   instalar.sh [--quitar]
set -euo pipefail
aqui="$(cd "$(dirname "$0")" && pwd)"
datos="$HOME/.local/share" destino="$HOME/.local/opt/pulso"

plasma() { busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$1" >/dev/null; }
hay_plasma() { command -v kpackagetool6 >/dev/null && busctl --user status org.kde.plasmashell >/dev/null 2>&1; }

if [ "${1:-}" = "--quitar" ]; then
    if hay_plasma; then
        plasma 'for (const p of panels()) p.widgets("co.andres.pulso").forEach(w => w.remove())' || true
        kpackagetool6 --type Plasma/Applet --remove co.andres.pulso >/dev/null || true
    fi
    systemctl --user disable --now pulso.service || true
    rm -rf -- "${destino:?}"
    rm -f -- "${HOME:?}/.config/systemd/user/pulso.service" "${datos:?}/dbus-1/services/co.andres.Pulso.service" \
        "${datos:?}/applications/co.andres.Pulso.desktop" "${HOME:?}/.local/bin/pulso" \
        "${datos:?}/icons/hicolor/scalable/apps/co.andres.Pulso.svg"
    echo "Pulso quedó desinstalado."
    exit 0
fi

command -v systemctl >/dev/null || { echo "Pulso necesita systemd para arrancar con su sesión." >&2; exit 1; }
faltan="$(ldd "$aqui/bin/pulso" "$aqui/plugins/platforms/libqwayland.so" 2>&1 | awk '/not found/ {print "  " $0}' | sort -u)"
if [ -n "$faltan" ]; then
    printf 'A su Linux le falta algo que Pulso necesita; no se instaló nada:\n%s\n' "$faltan" >&2
    exit 1
fi

# La versión nueva se copia al lado y se cambia de golpe, aunque la anterior esté corriendo.
rm -rf -- "${destino:?}.nuevo" "${destino:?}.previo"
mkdir -p "$destino.nuevo"
cp -r "$aqui"/{bin,lib,plugins,qml,LICENSE,TERCEROS.md,licencias} "$destino.nuevo/"
[ ! -e "$destino" ] || mv "$destino" "$destino.previo"
mv "$destino.nuevo" "$destino"

mkdir -p "$HOME/.local/bin"
ln -sfn "$destino/bin/pulso" "$HOME/.local/bin/pulso"
install -Dm644 "$aqui/datos/co.andres.Pulso.svg" "$datos/icons/hicolor/scalable/apps/co.andres.Pulso.svg"
install -Dm644 "$aqui/datos/co.andres.Pulso.desktop" "$datos/applications/co.andres.Pulso.desktop"
install -Dm644 "$aqui/datos/co.andres.Pulso.service" "$datos/dbus-1/services/co.andres.Pulso.service"
install -Dm644 "$aqui/datos/pulso.service" "$HOME/.config/systemd/user/pulso.service"

busctl --user call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus ReloadConfig >/dev/null
systemctl --user daemon-reload
systemctl --user enable pulso.service 2>/dev/null
if ! systemctl --user restart pulso.service; then
    echo "Pulso no arrancó. El motivo sale con: journalctl --user -u pulso -n 20" >&2
    exit 1
fi
rm -rf -- "${destino:?}.previo"

if hay_plasma; then
    kpackagetool6 --type Plasma/Applet --upgrade "$aqui/datos/plasmoide" >/dev/null 2>&1 \
        || kpackagetool6 --type Plasma/Applet --install "$aqui/datos/plasmoide" >/dev/null
    # Al primer panel superior; si no hay, al primero que exista. Solo si aún no está puesto.
    plasma 'const ps = panels(); if (!ps.some(p => p.widgets("co.andres.pulso").length)) {
        const p = ps.find(p => p.location === "top" && p.screen === 0) || ps[0]; if (p) p.addWidget("co.andres.pulso"); }'
    echo "Listo: los seis medidores ya están en su panel. Un clic abre el detalle."
else
    echo "Listo: Pulso ya está en la bandeja del sistema. Un clic abre el detalle."
fi
echo "¿Qué le pareció? Cuénteme: https://github.com/andresgarcia0313/pulso/issues/new/choose"
