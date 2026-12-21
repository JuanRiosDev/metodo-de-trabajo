<#
Genera el lanzador de una sesion de Claude Code en la nube para una ficha y lo abre en una ventana
propia: `claude --cloud` exige una terminal interactiva y falla si se corre desde un proceso sin ella.

El prompt se escribe en ASCII (sin tildes) y el lanzador con BOM, para que PowerShell 5.1 lo lea bien.

Uso:
  powershell -ExecutionPolicy Bypass -File lanzar-nube.ps1 -Repo C:\ruta\repo -Id P.28 `
    -Tema "que ningun listado traiga todo" -RamaFicha docs/ficha-p28 `
    -ArchivoFicha .docs/tareas/P28-paginacion.md -Modelo <ID> `
    [-Base claude/p28-paginacion-abc123] [-Salida C:\carpeta] [-SoloGenerar]

-Modelo: un ID exacto de "Modelos" en el CLAUDE.md del repo; con otro, corta sin abrir nada.
-Base: para una ronda de revision, la rama de la PR revisada (sin origin/).
-SoloGenerar: escribe el lanzador y no lo abre.
#>
param(
  [Parameter(Mandatory = $true)][string]$Repo,
  [Parameter(Mandatory = $true)][string]$Id,
  [Parameter(Mandatory = $true)][string]$Tema,
  [Parameter(Mandatory = $true)][string]$RamaFicha,
  [Parameter(Mandatory = $true)][string]$ArchivoFicha,
  [Parameter(Mandatory = $true)][ValidatePattern('^claude-[a-z]+(-[0-9]+)+$')][string]$Modelo,
  [string]$Base = '',
  [string]$Salida = $env:TEMP,
  [switch]$SoloGenerar
)
$ErrorActionPreference = 'Stop'

function ConvertTo-Ascii([string]$texto) {
  $descompuesto = $texto.Normalize([Text.NormalizationForm]::FormD)
  $sb = New-Object Text.StringBuilder
  foreach ($c in $descompuesto.ToCharArray()) {
    $cat = [Globalization.CharUnicodeInfo]::GetUnicodeCategory($c)
    if ($cat -eq [Globalization.UnicodeCategory]::NonSpacingMark) { continue }
    if ([int]$c -lt 128) { [void]$sb.Append($c) }
  }
  return $sb.ToString()
}

$Repo = (Resolve-Path $Repo).Path
$reglas = Join-Path $Repo 'CLAUDE.md'
$seccion = ''
if ((Test-Path $reglas) -and [IO.File]::ReadAllText($reglas) -match '(?ms)^#{2,4} Modelos\s*$(.*?)(?=^#{1,4} |\z)') {
  $seccion = $Matches[1]
}
if (-not $seccion.Contains('`' + $Modelo + '`')) {
  throw "No encuentro el modelo $Modelo en una seccion titulada 'Modelos' de $reglas"
}
# Rama principal del repo (main o master): la que origin dice hoy, si no la que quedo registrada (si
# existe), y si no main. El fetch va antes: set-head -a solo funciona si la rama nueva ya esta en
# origin/. Sin red o sin git en el PATH de PowerShell, cae en lo siguiente en vez de cortar.
$principal = 'main'
try { git -C $Repo fetch -q origin *> $null } catch { }
try { git -C $Repo remote set-head origin -a *> $null } catch { }
try {
  $cabeza = git -C $Repo symbolic-ref -q --short refs/remotes/origin/HEAD
  if ($LASTEXITCODE -eq 0 -and $cabeza) {
    git -C $Repo rev-parse -q --verify "$cabeza^{commit}" *> $null
    if ($LASTEXITCODE -eq 0) { $principal = $cabeza -replace '^origin/', '' }
  }
} catch { }
if ($Base) {
  $origen = "tu rama sale de origin/$Base (no de $principal), la PR va con base $Base, y no pusheas a esa rama ni le mergeas $principal"
} else {
  $origen = "tu rama sale de origin/$principal y la PR va contra $principal"
}
$prompt = "Ejecuta la tarea $Id ($Tema). La ficha NO esta en ${principal}: esta en la rama $RamaFicha. " +
  "Traela con: git fetch origin $RamaFicha y luego git checkout origin/$RamaFicha -- $ArchivoFicha, " +
  "y metela en tu primer commit. La ficha es el pedido completo: $origen. No toques ROADMAP.md. " +
  "Hace commits chicos y pushea despues de cada uno. Segui CLAUDE.md para la entrega en la nube."
# Sin comillas dobles: PowerShell 5.1 las pierde al pasar el prompt a claude.
$prompt = (ConvertTo-Ascii $prompt) -replace '"', ''

$nombre = 'nube-' + (($Id -replace '[^A-Za-z0-9]', '').ToLower()) + '.ps1'
$archivo = Join-Path $Salida $nombre
$linea1 = "Set-Location '" + ($Repo -replace "'", "''") + "'"
$linea2 = "claude --model $Modelo --cloud '" + ($prompt -replace "'", "''") + "'"
$contenido = $linea1 + "`r`n" + $linea2 + "`r`n"
[IO.File]::WriteAllText($archivo, $contenido, (New-Object Text.UTF8Encoding($true)))
Write-Output "Lanzador: $archivo"
Write-Output "Modelo: $Modelo"
Write-Output "Prompt: $prompt"

if (-not $SoloGenerar) {
  Start-Process powershell -ArgumentList '-NoExit', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $archivo + '"')
  Write-Output 'Abierto en una ventana propia.'
}
