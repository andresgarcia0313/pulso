; Instalador de Windows: un archivo, un clic, sin permisos de administrador.
; Copia todo a una carpeta temporal y deja el trabajo a instalar.ps1, que es el único que sabe instalar.
Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"
Name "Pulso"
OutFile "${SALIDA}"
RequestExecutionLevel user
SetCompressor /SOLID lzma
BrandingText "Pulso ${VERSION}"
VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "Pulso"
VIAddVersionKey "FileDescription" "Instalador de Pulso"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "Andrés García, licencia MIT"
!define MUI_ICON "..\..\interfaz\recursos\pulso.ico"
!define MUI_FINISHPAGE_TITLE "Listo, Pulso ya está en su barra"
!define MUI_FINISHPAGE_TEXT "Busque seis medidores junto al reloj. Un clic abre el detalle.$\r$\n$\r$\nPara quitarlo: Configuración > Aplicaciones > Pulso."
!define MUI_FINISHPAGE_LINK "Cuénteme qué le pareció"
!define MUI_FINISHPAGE_LINK_LOCATION "https://github.com/andresgarcia0313/pulso/issues/new/choose"
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_LANGUAGE "Spanish"

Section
    InitPluginsDir
    SetOutPath "$PLUGINSDIR\Pulso"
    File /r /x pruebas.exe /x qoffscreen.dll "${ORIGEN}/*"
    DetailPrint "Instalando..."
    ; Sysnative: este instalador es de 32 bits y desde un PowerShell de 32 no se ven los procesos de 64.
    nsExec::ExecToLog '"$WINDIR\Sysnative\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "$PLUGINSDIR\Pulso\instalar.ps1"'
    Pop $0
    SetOutPath "$TEMP"
    ${If} $0 != 0
        SetErrorLevel 1
        MessageBox MB_ICONSTOP "La instalación no terminó. El motivo está en la ventana de atrás." /SD IDOK
        Abort
    ${EndIf}
SectionEnd
