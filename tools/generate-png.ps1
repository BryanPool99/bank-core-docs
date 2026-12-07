# Genera un PNG por cada bloque Mermaid de los .md de fase-2.
# Uso:
#   .\generate-png.ps1
#   .\generate-png.ps1 -Size 2000 -Scale 2

[CmdletBinding()]
param(
    [string]$DocsRoot = '',
    [int]$Size = 2400,
    [double]$Scale = 2
)

$ErrorActionPreference = 'Stop'

# $PSScriptRoot no esta disponible al evaluar los valores por defecto de param
# en Windows PowerShell 5.1, por eso se resuelve aqui en el cuerpo.
if ([string]::IsNullOrWhiteSpace($DocsRoot)) {
    $DocsRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
}
else {
    $DocsRoot = (Resolve-Path $DocsRoot).Path
}

$tempRoot = Join-Path $env:TEMP 'opencode\mermaid'
New-Item -ItemType Directory -Force $tempRoot | Out-Null

# Resuelve el navegador: Chrome primero, Edge como respaldo.
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
$browser = if (Test-Path $chrome) { $chrome } elseif (Test-Path $edge) { $edge } else { $null }
if (-not $browser) {
    throw 'No se encontro Chrome ni Edge. Instala uno o ajusta puppeteer-config.json.'
}

$configPath = Join-Path $PSScriptRoot 'puppeteer-config.json'
$config = $null
if (Test-Path $configPath) {
    $config = Get-Content $configPath -Raw | ConvertFrom-Json
}
if (-not $config -or -not $config.executablePath -or -not (Test-Path $config.executablePath)) {
    $config = [ordered]@{
        executablePath = $browser
        args = @('--no-sandbox', '--disable-setuid-sandbox')
    }
}
$runtimeConfig = Join-Path $tempRoot 'puppeteer-config.json'
[System.IO.File]::WriteAllText(
    $runtimeConfig,
    ($config | ConvertTo-Json -Depth 5),
    (New-Object System.Text.UTF8Encoding($false))
)

$npx = (Get-Command npx.cmd -ErrorAction SilentlyContinue).Source
if (-not $npx) { $npx = (Get-Command npx -ErrorAction Stop).Source }

$markdownFiles = Get-ChildItem -Path $DocsRoot -Recurse -File -Filter *.md |
    Where-Object { $_.FullName -match '\\fase-2\\' -and $_.Name -ne 'README.md' } |
    Sort-Object FullName

$generated = New-Object System.Collections.Generic.List[string]
$failed = New-Object System.Collections.Generic.List[string]

foreach ($md in $markdownFiles) {
    $content = Get-Content $md.FullName -Raw
    $match = [regex]::Match($content, '(?s)```mermaid\s*(.*?)```')
    if (-not $match.Success) { continue }

    $mermaid = $match.Groups[1].Value.Trim()
    if ([string]::IsNullOrWhiteSpace($mermaid)) { continue }

    $pngDir = Join-Path $md.DirectoryName 'png'
    New-Item -ItemType Directory -Force $pngDir | Out-Null
    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($md.Name)
    $pngPath = Join-Path $pngDir "$baseName.png"
    $mmdPath = Join-Path $tempRoot ("$baseName-" + [guid]::NewGuid().ToString('N') + '.mmd')

    [System.IO.File]::WriteAllText(
        $mmdPath,
        $mermaid,
        (New-Object System.Text.UTF8Encoding($false))
    )

    Write-Host "Generando $($md.FullName.Replace($DocsRoot + '\', '')) -> png\$baseName.png" -ForegroundColor Cyan

    # npx escribe avisos en stderr; con ErrorActionPreference=Stop eso se
    # convierte en un error terminante. Se relaja solo durante la llamada.
    $previousErrorAction = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    & $npx -y '@mermaid-js/mermaid-cli' -i $mmdPath -o $pngPath --size $Size -b white -s $Scale -p $runtimeConfig 2>&1 |
        ForEach-Object { Write-Host "  $_" }
    $exitCode = $LASTEXITCODE
    $ErrorActionPreference = $previousErrorAction

    Remove-Item $mmdPath -Force -ErrorAction SilentlyContinue

    if ($exitCode -eq 0 -and (Test-Path $pngPath)) {
        $generated.Add($pngPath)
    }
    else {
        $failed.Add($md.FullName)
        Write-Warning "Fallo al generar $($md.Name)"
    }
}

Write-Host ""
Write-Host "PNG generados: $($generated.Count)" -ForegroundColor Green
$generated | ForEach-Object { Write-Host "  $($_.Replace($DocsRoot + '\', ''))" }

if ($failed.Count -gt 0) {
    Write-Host "Fallidos: $($failed.Count)" -ForegroundColor Red
    $failed | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
    exit 1
}
