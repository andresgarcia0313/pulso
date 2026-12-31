# Instala Pulso para el usuario actual, sin administrador. Uso: instalar.ps1 [-Quitar]
param([switch]$Quitar)
$ErrorActionPreference = 'Stop'
$destino = Join-Path $env:LOCALAPPDATA 'Programs\Pulso'
$previa = "$destino.previa"
$acceso = Join-Path ([Environment]::GetFolderPath('Programs')) 'Pulso.lnk'
$tarea = 'Pulso'
$registro = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Pulso'

function Detener {
    Stop-ScheduledTask -TaskName $tarea -ErrorAction SilentlyContinue
    # Dos pasadas: el proceso vigía podría abrir otro mientras se cierra.
    1..2 | ForEach-Object {
        Get-Process pulso -ErrorAction SilentlyContinue | Where-Object Path -like "$destino\*" | Stop-Process -Force -ErrorAction SilentlyContinue
        Start-Sleep -Milliseconds 800
    }
}
function Borrar([string]$carpeta) {
    if ($carpeta -like "$env:LOCALAPPDATA\Programs\Pulso*" -and (Test-Path $carpeta)) { Remove-Item $carpeta -Recurse }
}

# Si ya hay otro programa con el mismo nombre, no se toca.
$suya = Get-ScheduledTask -TaskName $tarea -ErrorAction SilentlyContinue
$arranca = if ($suya) { $suya.Actions[0].Execute } else { '' }
if (($suya -and $arranca -ne "$destino\pulso.exe") -or (-not $suya -and (Test-Path $destino) -and -not (Test-Path "$destino\qt.conf"))) {
    throw "Ya hay otro programa llamado Pulso en este equipo ($destino). No se tocó nada."
}

Detener
if ($Quitar) {
    Unregister-ScheduledTask -TaskName $tarea -Confirm:$false -ErrorAction SilentlyContinue
    if (Test-Path $acceso) { Remove-Item $acceso }
    if (Test-Path $registro) { Remove-Item $registro }
    Borrar $destino
    'Pulso quedó desinstalado.'
    return
}

# Si algo falla, vuelve a abrir la versión que ya estaba.
trap { Start-ScheduledTask -TaskName $tarea -ErrorAction SilentlyContinue; break }

# La versión anterior se guarda hasta que la nueva quede en su sitio.
Borrar $previa
if (Test-Path $destino) { Rename-Item $destino $previa }
try {
    New-Item $destino -ItemType Directory -Force | Out-Null
    Copy-Item (Join-Path $PSScriptRoot '*') $destino -Recurse -Exclude 'pruebas.exe', 'instalar.ps1', 'INVENTARIO.md'
    Copy-Item $PSCommandPath "$destino\desinstalar.ps1"
    if (-not (Test-Path "$destino\pulso.exe")) { throw 'La copia quedó incompleta.' }
} catch {
    Borrar $destino
    if (Test-Path $previa) { Rename-Item $previa $destino }
    throw
}

$enlace = (New-Object -ComObject WScript.Shell).CreateShortcut($acceso)
$enlace.TargetPath = "$destino\pulso.exe"
$enlace.WorkingDirectory = $destino
$enlace.Description = 'Temperatura, carga, procesador, memoria y disco'
$enlace.Save()

# Para que aparezca en Configuración > Aplicaciones, con su botón de desinstalar.
New-Item $registro -Force | Out-Null
$datos = @{
    DisplayName = 'Pulso'; DisplayIcon = "$destino\pulso.exe"; Publisher = 'Andrés García'
    DisplayVersion = (Get-Content "$destino\VERSION" -TotalCount 1); InstallLocation = $destino
    URLInfoAbout = 'https://github.com/andresgarcia0313/pulso'
    UninstallString = "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$destino\desinstalar.ps1`" -Quitar"
}
$datos.GetEnumerator() | ForEach-Object { Set-ItemProperty $registro $_.Key $_.Value }
'NoModify', 'NoRepair' | ForEach-Object { Set-ItemProperty $registro $_ 1 -Type DWord }

# Arranca al iniciar sesión, sin privilegios. Si se cae, lo reabre su propio vigía (pulso.exe sin argumentos).
$quien = [Security.Principal.WindowsIdentity]::GetCurrent().Name   # por ssh, USERDOMAIN no es el equipo
$ajustes = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable `
    -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskName $tarea -Force -ErrorAction Stop -Settings $ajustes `
    -Action (New-ScheduledTaskAction -Execute "$destino\pulso.exe" -WorkingDirectory $destino) `
    -Trigger (New-ScheduledTaskTrigger -AtLogOn -User $quien) `
    -Principal (New-ScheduledTaskPrincipal -UserId $quien -LogonType Interactive -RunLevel Limited) | Out-Null
Start-ScheduledTask -TaskName $tarea -ErrorAction Stop

# Instalado es que esté corriendo. Si no arranca, vuelve la versión que sí servía.
$abierto = $false
foreach ($i in 1..20) {
    Start-Sleep -Milliseconds 750
    if (@(Get-Process pulso -ErrorAction SilentlyContinue | Where-Object Path -like "$destino\*").Count -ge 2) { $abierto = $true; break }
}
if (-not $abierto) {
    Detener
    if (Test-Path $previa) { Borrar $destino; Rename-Item $previa $destino }
    throw 'Pulso se copió pero no arrancó.'
}
Borrar $previa
"Pulso quedó instalado en $destino"
