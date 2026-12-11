# Sincroniza los contratos OpenAPI desde cada microservicio hacia bank-core-docs/openapi.
# Uso:
#   .\sync-openapi.ps1          Copia los contratos actualizados.
#   .\sync-openapi.ps1 -Check   Solo reporta diferencias.

[CmdletBinding()]
param(
    [switch]$Check
)

$ErrorActionPreference = 'Stop'

$docsRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$fase1Root = (Resolve-Path (Join-Path $docsRoot '..')).Path
$projectRoot = (Resolve-Path (Join-Path $fase1Root '..')).Path
$services = @(
    @{ Source = "$fase1Root\customer-service"; FileName = 'customer-service-openapi.yml' },
    @{ Source = "$fase1Root\account-service"; FileName = 'account-service-openapi.yml' },
    @{ Source = "$fase1Root\credit-service"; FileName = 'credit-service-openapi.yml' },
    @{ Source = "$fase1Root\transaction-service"; FileName = 'transaction-service-openapi.yml' },
    @{ Source = "$projectRoot\fase-3\bank-auth-service"; FileName = 'auth-service-openapi.yml' },
    @{ Source = "$projectRoot\fase-3\bank-debit-card-service"; FileName = 'debit-card-service-openapi.yml' },
    @{ Source = "$projectRoot\fase-3\bank-yanki-service"; FileName = 'yanki-service-openapi.yml' }
)

$differences = 0
$copied = 0
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Get-NormalizedContent([string]$path) {
    # Git puede entregar los archivos con CRLF en Windows; la comparacion ignora ese detalle.
    return ([System.IO.File]::ReadAllText($path) -replace "`r`n", "`n")
}

foreach ($service in $services) {
    $fileName = $service.FileName
    $source = Join-Path $service.Source "src\main\resources\openapi\$fileName"
    $target = Join-Path $docsRoot "openapi\$fileName"

    if (-not (Test-Path $source)) {
        Write-Warning "No existe el contrato de origen: $source"
        continue
    }

    $sourceContent = Get-NormalizedContent $source
    $targetContent = if (Test-Path $target) { Get-NormalizedContent $target } else { $null }

    if ($sourceContent -ceq $targetContent) {
        Write-Host "[OK]      $fileName" -ForegroundColor Green
        continue
    }

    $differences++
    if ($Check) {
        Write-Host "[DIFERENTE] $fileName (origen: $((Get-Item $source).Length) bytes)" -ForegroundColor Yellow
    }
    else {
        [System.IO.File]::WriteAllText($target, $sourceContent, $utf8NoBom)
        $copied++
        Write-Host "[COPIADO] $fileName" -ForegroundColor Cyan
    }
}

Write-Host ""
if ($Check) {
    if ($differences -eq 0) {
        Write-Host "Todos los contratos estan sincronizados." -ForegroundColor Green
    }
    else {
        Write-Host "$differences contrato(s) desactualizado(s). Ejecuta el script sin -Check para copiarlos." -ForegroundColor Yellow
    }
}
else {
    Write-Host "Contratos copiados: $copied. Sin cambios: $($services.Count - $copied)." -ForegroundColor Green
}
