# Instala Pulso en Windows 11, solo para su usuario y sin permisos de administrador.
#   irm https://raw.githubusercontent.com/andresgarcia0313/pulso/main/instalar.ps1 | iex
# Para quitarlo: Configuración > Aplicaciones > Pulso > Desinstalar
& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'   # la barra de avance vuelve lenta la descarga
    $origen = if ($env:PULSO_ORIGEN) { $env:PULSO_ORIGEN } else { 'https://github.com/andresgarcia0313/pulso/releases/latest/download' }
    $paquete = 'Pulso-windows-x64.zip'
    $trabajo = Join-Path $env:TEMP ('pulso-' + [guid]::NewGuid().ToString('N'))
    New-Item $trabajo -ItemType Directory | Out-Null
    try {
        Write-Host "Bajando $paquete..."
        Invoke-WebRequest "$origen/$paquete" -OutFile "$trabajo\$paquete" -UseBasicParsing
        Invoke-WebRequest "$origen/SHA256SUMS" -OutFile "$trabajo\SHA256SUMS" -UseBasicParsing

        # Lo que llegó tiene que ser exactamente lo que se publicó.
        $linea = Get-Content "$trabajo\SHA256SUMS" | Where-Object { $_ -match "\s$([regex]::Escape($paquete))$" }
        $obtenida = (Get-FileHash "$trabajo\$paquete" -Algorithm SHA256).Hash
        if (-not $linea -or ($linea -split '\s+')[0] -ne $obtenida) {
            throw 'La descarga no coincide con la publicada. No se instaló nada; intente de nuevo.'
        }
        Expand-Archive "$trabajo\$paquete" $trabajo
        # En un proceso aparte: así funciona aunque el equipo no permita ejecutar scripts sueltos.
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$trabajo\Pulso\instalar.ps1"
        if ($LASTEXITCODE -ne 0) { throw 'La instalación no terminó. Cuénteme qué salió: https://github.com/andresgarcia0313/pulso/issues' }
    } finally {
        Remove-Item $trabajo -Recurse -ErrorAction SilentlyContinue
    }
}
