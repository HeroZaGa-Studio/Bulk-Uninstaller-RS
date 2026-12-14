# Script PowerShell para sincronización de iconos BURS
# Trabajas en la carpeta "icons" (o "icons/icons png") y este script los distribuye automáticamente a sus crates y carpetas de empaquetado correspondientes.

param(
    [string]$RootIconsDir = "E:\Github\Yishian Labs\Bulk-Uninstaller-RS\icons"
)

Write-Host "=== BURS Icon Distributor & Sync ===" -ForegroundColor Cyan

# Si los iconos están en "icons png" dentro de icons, buscar allí o en la raíz de icons
$SourceDir = Join-Path $RootIconsDir "icons png"
if (-not (Test-Path $SourceDir)) {
    $SourceDir = $RootIconsDir
}

Write-Host "Usando origen de iconos: $SourceDir" -ForegroundColor Yellow

$mappings = @{
    "app.ico"   = "E:\Github\Yishian Labs\Bulk-Uninstaller-RS\crates\bcu-ui\assets\app.ico"
    "cli.ico"   = "E:\Github\Yishian Labs\Bulk-Uninstaller-RS\crates\bcu-cli\assets\cli.ico"
    "auto.ico"  = "E:\Github\Yishian Labs\Bulk-Uninstaller-RS\crates\bcu-automatizer\assets\auto.ico"
    "setup.ico" = "E:\Github\Yishian Labs\Bulk-Uninstaller-RS\packaging\assets\setup.ico"
    "unins.ico" = "E:\Github\Yishian Labs\Bulk-Uninstaller-RS\packaging\assets\unins.ico"
}

foreach ($key in $mappings.Keys) {
    $src = Join-Path $SourceDir $key
    $dest = $mappings[$key]
    
    if (Test-Path $src) {
        $destDir = Split-Path $dest -Parent
        if (-not (Test-Path $destDir)) {
            New-Item -ItemType Directory -Path $destDir | Out-Null
        }
        Copy-Item -Path $src -Destination $dest -Force
        Write-Host "[Sincronizado] $key -> $dest" -ForegroundColor Green
    } else {
        Write-Warning "[Advertencia] No se encontró '$key' en $SourceDir"
    }
}

Write-Host "¡Distribución de iconos finalizada con éxito!" -ForegroundColor Cyan
