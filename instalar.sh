#!/bin/bash
# Instala Pulso en Mac o Linux, solo para tu usuario y sin pedir clave de administrador.
#   curl -fsSL https://raw.githubusercontent.com/andresgarcia0313/pulso/main/instalar.sh | bash
# Para quitarlo: la misma orden terminada en «| bash -s -- --quitar»
set -euo pipefail

principal() {
    local origen="${PULSO_ORIGEN:-https://github.com/andresgarcia0313/pulso/releases/latest/download}" paquete
    case "$(uname -s)-$(uname -m)" in
        Darwin-arm64) paquete=Pulso-mac.tar.gz ;;
        Linux-x86_64) paquete=Pulso-linux-x86_64.tar.gz ;;
        Darwin-*) echo "Por ahora Pulso necesita un Mac con chip de Apple (M1 o posterior)." >&2; exit 1 ;;
        *) echo "Todavía no hay Pulso para $(uname -s) $(uname -m)." >&2; exit 1 ;;
    esac

    trabajo="$(mktemp -d)"
    trap 'rm -rf -- "${trabajo:?}"' EXIT
    echo "Bajando $paquete..."
    curl -fsSL --retry 2 -o "$trabajo/$paquete" "$origen/$paquete"
    curl -fsSL --retry 2 -o "$trabajo/SHA256SUMS" "$origen/SHA256SUMS"

    # Lo que llegó tiene que ser exactamente lo que se publicó.
    local esperada obtenida
    esperada="$(awk -v p="$paquete" '$2 == p {print $1}' "$trabajo/SHA256SUMS")"
    if command -v sha256sum >/dev/null; then
        obtenida="$(sha256sum "$trabajo/$paquete")"
    else
        obtenida="$(shasum -a 256 "$trabajo/$paquete")"
    fi
    if [ -z "$esperada" ] || [ "$esperada" != "${obtenida%% *}" ]; then
        echo "La descarga no coincide con la publicada. No se instaló nada; intenta de nuevo." >&2
        exit 1
    fi

    tar -xzf "$trabajo/$paquete" -C "$trabajo"
    "$trabajo/Pulso/instalar.sh" "$@"
}

principal "$@"
