<#
.SYNOPSIS
    Compila y empaqueta los artefactos de lanzamiento de BUninstaller RS en `target\packages\`:
    - Instaladores de Inno Setup 7 (`*-setup.exe`, incluido Universal si se compilan x64/x86/arm64).
    - Paquete Portable ZIP (`*-windows-portable.zip` con `portable.txt`).
    - Archivo de verificacion `SHA256SUMS.txt`.

.EXAMPLE
    .\scripts\build-release.ps1
    .\scripts\build-release.ps1 -SkipBuild
    .\scripts\build-release.ps1 -Arch all
#>

param(
    [Parameter(Mandatory = $false)]
    [ValidateSet("auto", "x64", "x86", "arm64", "all")]
    [string[]]$Arch = @("auto"),

    [Parameter(Mandatory = $false)]
    [switch]$SkipBuild,

    [Parameter(Mandatory = $false)]
    [switch]$Clean
)

$ErrorActionPreference = "Stop"
$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$CargoPath = Join-Path $RootDir "Cargo.toml"
$IssPath = Join-Path $RootDir "packaging\bulk-uninstaller.iss"
$OutDir = Join-Path $RootDir "target\packages"
$ToolsDir = Join-Path $RootDir "target\tools"
$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

if (-not (Test-Path -LiteralPath $CargoPath)) {
    throw "No se encontro $CargoPath"
}

$cargoRaw = Get-Content -LiteralPath $CargoPath -Raw -Encoding UTF8
$Ver = ([regex]::Match($cargoRaw, '(?ms)\[workspace\.package\][^\[]*?version\s*=\s*"([^"]+)"')).Groups[1].Value.Trim()
if (-not $Ver) {
    throw "No se pudo leer la version desde $CargoPath"
}
$NumVer = ($Ver -split '-')[0]

function Clear-DistDir {
    param([string]$DistDir, [string]$Filter = "*")
    if (-not (Test-Path -LiteralPath $DistDir)) { return }
    Get-ChildItem -Path $DistDir -File -Filter $Filter -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
}

function Write-Sha256Sums {
    param([string]$DistDir)
    if (-not (Test-Path -LiteralPath $DistDir)) { return }
    $sumFile = Join-Path $DistDir "SHA256SUMS.txt"
    $lines = Get-ChildItem -Path $DistDir -File | Where-Object { $_.Name -ne "SHA256SUMS.txt" } | Sort-Object Name | ForEach-Object {
        $hash = (Get-FileHash -Path $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
        "$hash  $($_.Name)"
    }
    [System.IO.File]::WriteAllLines($sumFile, $lines, $Utf8NoBom)
}

function Get-InnoCompiler {
    $candidates = @(
        (Join-Path $env:ProgramFiles "Inno Setup 7\ISCC.exe"),
        (Join-Path ${env:ProgramFiles(x86)} "Inno Setup 7\ISCC.exe"),
        (Join-Path $env:LOCALAPPDATA "Programs\Inno Setup 7\ISCC.exe")
    )
    foreach ($c in $candidates) {
        if ($c -and (Test-Path -LiteralPath $c)) { return $c }
    }
    $cmd = Get-Command "ISCC.exe" -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    throw "No se encontro Inno Setup 7 (ISCC.exe). Instalalo para generar los instaladores."
}

function Ensure-Rcedit {
    New-Item -ItemType Directory -Path $ToolsDir -Force | Out-Null
    $rceditPath = Join-Path $ToolsDir "rcedit.exe"
    if (-not (Test-Path -LiteralPath $rceditPath)) {
        Write-Host "Descargando rcedit-x86.exe para icono del desinstalador..." -ForegroundColor Yellow
        Invoke-WebRequest -Uri "https://github.com/electron/rcedit/releases/latest/download/rcedit-x86.exe" -OutFile $rceditPath -UseBasicParsing
    }
}

function New-PortableZip {
    param(
        [hashtable]$Payloads,
        [string]$OutputZipPath
    )
    $stage = Join-Path ([System.IO.Path]::GetTempPath()) ("burs_portable_" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $stage -Force | Out-Null
    try {
        $rootArch = if ($Payloads.ContainsKey("x64")) { "x64" } else { @($Payloads.Keys)[0] }
        $rootSet = $Payloads[$rootArch]
        Copy-Item -LiteralPath $rootSet.Ui   -Destination (Join-Path $stage "BUninstaller-RS.exe") -Force
        Copy-Item -LiteralPath $rootSet.Auto -Destination (Join-Path $stage "BURS-Automatizer.exe") -Force
        Copy-Item -LiteralPath $rootSet.Cli  -Destination (Join-Path $stage "BURS-CLI.exe") -Force
        [System.IO.File]::WriteAllText((Join-Path $stage "portable.txt"), "portable=1`n", $Utf8NoBom)

        foreach ($subArch in @("x86", "arm64")) {
            if ($subArch -ne $rootArch -and $Payloads.ContainsKey($subArch)) {
                $subDir = Join-Path $stage $subArch
                New-Item -ItemType Directory -Path $subDir -Force | Out-Null
                $subSet = $Payloads[$subArch]
                Copy-Item -LiteralPath $subSet.Ui   -Destination (Join-Path $subDir "BUninstaller-RS.exe") -Force
                Copy-Item -LiteralPath $subSet.Auto -Destination (Join-Path $subDir "BURS-Automatizer.exe") -Force
                Copy-Item -LiteralPath $subSet.Cli  -Destination (Join-Path $subDir "BURS-CLI.exe") -Force
                [System.IO.File]::WriteAllText((Join-Path $subDir "portable.txt"), "portable=1`n", $Utf8NoBom)
            }
        }

        Compress-Archive -Path (Join-Path $stage "*") -DestinationPath $OutputZipPath -CompressionLevel Optimal -Force
    } finally {
        Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue
    }
}

$Iscc = Get-InnoCompiler
Ensure-Rcedit
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
if ($Clean) {
    Clear-DistDir -DistDir $OutDir
}

# Resolver arquitecturas solicitadas
$selected = [System.Collections.Generic.List[string]]::new()
foreach ($a in $Arch) {
    $low = $a.Trim().ToLowerInvariant()
    if ($low -eq "all") {
        foreach ($x in @("x64", "x86", "arm64")) {
            if (-not $selected.Contains($x)) { $selected.Add($x) }
        }
    } elseif ($low -eq "auto") {
        if (-not $selected.Contains("x64")) { $selected.Add("x64") }
    } else {
        if (-not $selected.Contains($low)) { $selected.Add($low) }
    }
}

$useDefaultHost = ($Arch.Count -eq 1 -and $Arch[0].Trim().ToLowerInvariant() -eq "auto")
$tripleMap = @{
    "x64"   = "x86_64-pc-windows-msvc"
    "x86"   = "i686-pc-windows-msvc"
    "arm64" = "aarch64-pc-windows-msvc"
}

$Payloads = @{}

Push-Location $RootDir
try {
    foreach ($a in $selected) {
        if ($useDefaultHost) {
            if (-not $SkipBuild) {
                Write-Host "=== Compilando release (host x64) ===" -ForegroundColor Cyan
                cargo build --release --workspace
                if ($LASTEXITCODE -ne 0) { throw "Fallo cargo build --release" }
            }
            $relDir = Join-Path $RootDir "target\release"
        } else {
            $triple = $tripleMap[$a]
            if (-not $SkipBuild) {
                Write-Host "=== Compilando release ($triple) ===" -ForegroundColor Cyan
                cargo build --release --target $triple --workspace
                if ($LASTEXITCODE -ne 0) { throw "Fallo cargo build --release --target $triple" }
            }
            $relDir = Join-Path $RootDir "target\$triple\release"
        }

        $uiExe   = Join-Path $relDir "BUninstaller-RS.exe"
        $autoExe = Join-Path $relDir "BURS-Automatizer.exe"
        $cliExe  = Join-Path $relDir "BURS-CLI.exe"
        foreach ($exe in @($uiExe, $autoExe, $cliExe)) {
            if (-not (Test-Path -LiteralPath $exe)) {
                throw "Falta binario compilado: $exe"
            }
        }

        $Payloads[$a] = @{ Ui = $uiExe; Auto = $autoExe; Cli = $cliExe }

        Write-Host "=== Generando instalador Inno Setup 7 ($a) ===" -ForegroundColor Cyan
        & $Iscc "/Q" `
            "/DAppVersion=$NumVer" `
            "/DArch=$a" `
            "/DUniversalMode=0" `
            "/DPayloadUiExe=$uiExe" `
            "/DPayloadAutoExe=$autoExe" `
            "/DPayloadCliExe=$cliExe" `
            "/DOutputDir=$OutDir" `
            "/DOutputBaseFilename=bulk-uninstaller-rs-$Ver-windows-$a-setup" `
            $IssPath
        if ($LASTEXITCODE -ne 0) { throw "Fallo ISCC para $a" }
    }

    if ($Payloads.ContainsKey("x64") -and $Payloads.ContainsKey("x86") -and $Payloads.ContainsKey("arm64")) {
        Write-Host "=== Generando instalador Universal (x64/x86/ARM64) ===" -ForegroundColor Cyan
        & $Iscc "/Q" `
            "/DAppVersion=$NumVer" `
            "/DUniversalMode=1" `
            "/DPayloadUiExeX64=$($Payloads['x64'].Ui)" `
            "/DPayloadAutoExeX64=$($Payloads['x64'].Auto)" `
            "/DPayloadCliExeX64=$($Payloads['x64'].Cli)" `
            "/DPayloadUiExeX86=$($Payloads['x86'].Ui)" `
            "/DPayloadAutoExeX86=$($Payloads['x86'].Auto)" `
            "/DPayloadCliExeX86=$($Payloads['x86'].Cli)" `
            "/DPayloadUiExeArm64=$($Payloads['arm64'].Ui)" `
            "/DPayloadAutoExeArm64=$($Payloads['arm64'].Auto)" `
            "/DPayloadCliExeArm64=$($Payloads['arm64'].Cli)" `
            "/DOutputDir=$OutDir" `
            "/DOutputBaseFilename=bulk-uninstaller-rs-$Ver-windows-setup" `
            $IssPath
        if ($LASTEXITCODE -ne 0) { throw "Fallo ISCC Universal" }
    }

    Write-Host "=== Generando ZIP portable ===" -ForegroundColor Cyan
    $zipPath = Join-Path $OutDir "bulk-uninstaller-rs-$Ver-windows-portable.zip"
    New-PortableZip -Payloads $Payloads -OutputZipPath $zipPath

    Write-Sha256Sums -DistDir $OutDir
    Write-Host "`nArtefactos generados en ${OutDir}:" -ForegroundColor Green
    Get-ChildItem -LiteralPath $OutDir -File | Select-Object Name, Length | Format-Table -AutoSize
} finally {
    Pop-Location
}
