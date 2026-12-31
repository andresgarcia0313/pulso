#!/usr/bin/env bash
# Baja del sitio oficial el Qt de Windows para llvm-mingw, que los instaladores habituales de Qt aún no encuentran.
#   bajar-qt.sh <carpeta donde queda 6.12.1/llvm-mingw_64>
set -euo pipefail
destino="${1:?falta la carpeta}"
base=https://download.qt.io/online/qtsdkrepository/windows_x86/desktop/qt6_6121/qt6_6121_llvm_mingw
serie=6.12.1-0-202611180427 sufijo=-Windows-Windows_11_24H2-Clang-Windows-Windows_11_24H2-X86_64.7z

bajar() {
    local archivo="$serie$2$sufijo"
    curl -fsSL --retry 3 -o "$destino/$archivo" "$base/$1/$archivo"
    echo "$(curl -fsSL --retry 3 "$base/$1/$archivo.sha1" | cut -c1-40)  $destino/$archivo" | sha1sum -c
    7z x -y -bso0 -o"$qt" "$destino/$archivo"
}
qt="$destino/6.12.1/llvm-mingw_64"
mkdir -p "$qt"
for modulo in qtbase qtsvg qtdeclarative; do bajar qt.qt6.6121.win64_llvm_mingw "$modulo"; done
bajar qt.qt6.6121.addons.qtshadertools.win64_llvm_mingw qtshadertools
test -d "$qt/lib/cmake/Qt6Quick"
