# Instala World Atlas 0.4.1 en Horizon Offline Launcher para Windows.
#
#   irm https://github.com/teamnotus/Horizon-Offline-Launcher/releases/download/world-atlas-0.4.1-283cc14/install.ps1 | iex
#
# El mod va compilado para el build Nightly 2026-11-26 - 283cc14. En otra nightly
# el juego lo rechaza por ABI.
#
# Opciones:
#   -Uninstall   quita el mod (deja el mirador wasm std, que el juego usa igual).

[CmdletBinding()]
param(
    [switch]$Uninstall
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0

$Repo      = 'teamnotus/Horizon-Offline-Launcher'
$Tag       = 'world-atlas-0.4.1-283cc14'
$Version   = 'nightly-2026-11-26-283cc14'
$ZipName   = 'world-atlas-283cc14.zip'
$ZipSha    = 'ab9c0c475e80b932f93f0daeb7f7d17a5aed211adc930032bd702110c34ecc1e'
$HmodName  = 'world_atlas-0.4.1.hmod'
$HmodSha   = 'fdbfd732a0ef7b01517f75c64035c4acb26227a942dae4287556bc7e84165fef'
$WasmName  = 'horizon-wasm-std.wasm'
$WasmSha   = '3c647d91c7c943ffb65a31ec406392de328daa7a6d2779e44e71c3561068b7dc'
$ModId     = 'world_atlas'

function Say([string]$Text) { Write-Host $Text }
function Step([string]$Text) { Write-Host ""; Write-Host "==> $Text" -ForegroundColor Cyan }
function Ok([string]$Text)   { Write-Host "    $Text" -ForegroundColor Green }
function Warn([string]$Text) { Write-Host "    $Text" -ForegroundColor Yellow }
function Die([string]$Text)  {
    Write-Host ""
    Write-Host "ERROR: $Text" -ForegroundColor Red
    exit 1
}

# Una carpeta de datos configurada a mano (Settings > Data folder) manda sobre el
# valor por defecto, igual que en el launcher: %APPDATA%\horizon-launcher-location\location.json.
function Read-Location {
    $roots = @{ game = $null; launcher = $null }
    $file = Join-Path (Join-Path $env:APPDATA 'horizon-launcher-location') 'location.json'
    if (-not (Test-Path -LiteralPath $file)) { return $roots }
    try {
        $json = Get-Content -LiteralPath $file -Raw | ConvertFrom-Json
        $r = $json.PSObject.Properties['roots']
        if ($r -and $r.Value) {
            $game = $r.Value.PSObject.Properties['game']
            $launcher = $r.Value.PSObject.Properties['launcher']
            if ($game -and $game.Value) { $roots.game = [string]$game.Value }
            if ($launcher -and $launcher.Value) { $roots.launcher = [string]$launcher.Value }
        }
    } catch {
        Warn "No pude leer $file; uso las carpetas por defecto."
    }
    return $roots
}

if (-not $env:APPDATA) { Die 'No hay %APPDATA%; esto no parece un Windows normal.' }

$location = Read-Location

if ($env:HORIZON_HOME) {
    $GameHome = $env:HORIZON_HOME
} elseif ($location.game) {
    $GameHome = $location.game
} else {
    $GameHome = Join-Path $env:APPDATA 'horizon'
}

if ($env:HORIZON_LAUNCHER_HOME) {
    $LauncherHome = $env:HORIZON_LAUNCHER_HOME
} elseif ($location.launcher) {
    $LauncherHome = $location.launcher
} else {
    $LauncherHome = Join-Path $env:APPDATA 'horizon-launcher'
}

$VersionDir = Join-Path (Join-Path $LauncherHome 'versions') $Version
$ModsDir    = Join-Path $GameHome 'horizon-mods'
$ModsList   = Join-Path $GameHome 'horizon-mods.txt'
$HmodPath   = Join-Path $ModsDir $HmodName
$WasmPath   = Join-Path $VersionDir $WasmName
$ClientExe  = Join-Path $VersionDir 'horizon-client.exe'

Say "Horizon Offline Launcher - World Atlas 0.4.1"
Say "  juego:    $GameHome"
Say "  version:  $Version"

# El juego reescribe el .hmod y horizon-mods.txt al salir: con el juego abierto, no.
$running = @(Get-Process -Name 'horizon-client', 'horizon-offline-launcher' -ErrorAction SilentlyContinue)
if ($running.Count -gt 0) {
    Die "Cierra Horizon (y el launcher) antes de ejecutar esto. Procesos abiertos: $(($running | ForEach-Object { $_.ProcessName }) -join ', ')"
}

if (-not (Test-Path -LiteralPath $ClientExe)) {
    $have = @()
    $versionsDir = Join-Path $LauncherHome 'versions'
    if (Test-Path -LiteralPath $versionsDir) {
        $have = @(Get-ChildItem -LiteralPath $versionsDir -Directory |
            Where-Object { $_.Name -like 'nightly-*' } |
            ForEach-Object { '    ' + $_.Name })
    }
    $lines = @(
        "No encuentro $ClientExe.",
        '',
        "World Atlas 0.4.1 esta compilado para $Version y solo carga en ese build.",
        'Instala esa nightly desde el launcher (Versions > Nightly) y vuelve a ejecutar.'
    )
    if ($have.Count -gt 0) {
        $lines += ''
        $lines += 'Nightlies instaladas:'
        $lines += $have
    }
    Die ($lines -join "`n")
}

if ($Uninstall) {
    Step "Quitando World Atlas"
    if (Test-Path -LiteralPath $HmodPath) {
        Remove-Item -LiteralPath $HmodPath -Force
        Ok "Borrado $HmodPath"
    } else {
        Warn "No estaba instalado en $HmodPath"
    }
    if (Test-Path -LiteralPath $ModsList) {
        $kept = @(Get-Content -LiteralPath $ModsList |
            Where-Object { $_ -notmatch '^\s*mod\.world_atlas\s*:' })
        Set-Content -LiteralPath $ModsList -Value $kept -Encoding Ascii
        Ok "Quitado mod.world_atlas de horizon-mods.txt"
    }
    Say ""
    Say "Listo. Abre Horizon: ya no carga World Atlas."
    exit 0
}

$tmpRoot = if ($env:TEMP) { $env:TEMP } elseif ($env:TMP) { $env:TMP } else { [IO.Path]::GetTempPath() }
$tmp = Join-Path $tmpRoot ('world-atlas-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp -Force | Out-Null

try {
    Step "Descargando el paquete"
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $zip = Join-Path $tmp $ZipName
    $url = "https://github.com/$Repo/releases/download/$Tag/$ZipName"
    try {
        Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
    } catch {
        Die "No pude descargar $url`n$($_.Exception.Message)"
    }
    $zipHash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($zipHash -ne $ZipSha) {
        Die "El paquete no coincide (SHA-256 $zipHash). Vuelve a descargarlo: puede estar truncado o modificado."
    }
    Ok "$([math]::Round((Get-Item -LiteralPath $zip).Length / 1MB, 1)) MB, SHA-256 correcto"

    Step "Descomprimiendo"
    Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force
    $srcHmod = Join-Path $tmp $HmodName
    $srcWasm = Join-Path $tmp $WasmName
    foreach ($pair in @(@($srcHmod, $HmodSha, 'World Atlas'), @($srcWasm, $WasmSha, 'wasm std'))) {
        if (-not (Test-Path -LiteralPath $pair[0])) { Die "Falta $($pair[0]) en el paquete." }
        $got = (Get-FileHash -LiteralPath $pair[0] -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($got -ne $pair[1]) { Die "El $($pair[2]) del paquete esta danado (SHA-256 $got)." }
    }
    Ok "Contenido verificado"

    Step "Instalando el mod y el miembro wasm std"
    New-Item -ItemType Directory -Path $ModsDir -Force | Out-Null
    if (Test-Path -LiteralPath $HmodPath) {
        $old = (Get-FileHash -LiteralPath $HmodPath -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($old -eq $HmodSha) {
            Ok "El .hmod ya estaba en su sitio"
            $copyHmod = $false
        } else {
            $backup = $HmodPath + '.bak'
            Copy-Item -LiteralPath $HmodPath -Destination $backup -Force
            Warn "Habia otro .hmod: guardado como $backup"
            $copyHmod = $true
        }
    } else {
        $copyHmod = $true
    }
    if ($copyHmod) {
        Copy-Item -LiteralPath $srcHmod -Destination $HmodPath -Force
        Ok "copiado a $HmodPath"
    }

    $old = $null
    if (Test-Path -LiteralPath $WasmPath) {
        $old = (Get-FileHash -LiteralPath $WasmPath -Algorithm SHA256).Hash.ToLowerInvariant()
    }
    if ($old -eq $WasmSha) {
        Ok "El wasm std ya estaba en su sitio"
    } else {
        if ($old) { Warn "Habia otro $WasmName; se reemplaza" }
        Copy-Item -LiteralPath $srcWasm -Destination $WasmPath -Force
        Ok "copiado a $WasmPath"
    }

    Step "Activando el mod"
    $lines = @()
    if (Test-Path -LiteralPath $ModsList) {
        $lines = @(Get-Content -LiteralPath $ModsList |
            Where-Object { $_ -notmatch '^\s*mod\.world_atlas\s*:' })
    }
    $lines += "mod.$($ModId):true"
    Set-Content -LiteralPath $ModsList -Value $lines -Encoding Ascii
    Ok "mod.$($ModId):true en $ModsList"

    Say ""
    Say "Listo. Abre Horizon en $Version y pulsa M."
    Say "  M  mapa   N  minimapa   J  waypoint   Z  ampliar   [ ] zoom"
    Say ""
    Say "Si no aparece: Options > Mods y activa World Atlas."
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
