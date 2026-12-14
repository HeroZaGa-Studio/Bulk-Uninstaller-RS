<#
.SYNOPSIS
    Sincroniza los iconos desde `icons/` (o `icons/icons png/`) hacia `assets/icons/`.
    - Copia `.ico` directo o convierte `.png` a `.ico` multi-resolucion (16, 24, 32, 48, 64, 128, 256 px).
#>

param(
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$IconsRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $IconsRoot

function Ensure-Dir {
    param([string]$Path)
    if (-not $DryRun -and -not (Test-Path -LiteralPath $Path)) {
        New-Item -ItemType Directory -Path $Path -Force | Out-Null
    }
}

function Resize-SquareBitmap {
    param(
        [System.Drawing.Image]$Source,
        [int]$Size
    )
    $bmp = New-Object System.Drawing.Bitmap($Size, $Size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    try {
        $g.Clear([System.Drawing.Color]::Transparent)
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
        $g.DrawImage($Source, 0, 0, $Size, $Size)
    } finally {
        $g.Dispose()
    }
    return $bmp
}

function Convert-PngToIco {
    param(
        [string]$PngPath,
        [string]$OutIcoPath
    )

    if ($DryRun) {
        Write-Host "  [DryRun] Convert PNG -> ICO: $PngPath -> $OutIcoPath"
        return
    }

    $src = [System.Drawing.Image]::FromFile($PngPath)
    $sizes = @(16, 24, 32, 48, 64, 128, 256)
    $entries = New-Object System.Collections.Generic.List[byte[]]

    try {
        foreach ($sz in $sizes) {
            $bmp = Resize-SquareBitmap -Source $src -Size $sz
            try {
                if ($sz -ge 256) {
                    $ms = New-Object System.IO.MemoryStream
                    try {
                        $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
                        $entries.Add($ms.ToArray())
                    } finally {
                        $ms.Dispose()
                    }
                } else {
                    $pxBytes = $sz * $sz * 4
                    $andStride = [int]([Math]::Ceiling($sz / 32.0) * 4)
                    $andBytes = $andStride * $sz
                    $dib = New-Object byte[] (40 + $pxBytes + $andBytes)
                    $bw = New-Object System.IO.BinaryWriter((New-Object System.IO.MemoryStream($dib, $true)))
                    try {
                        $bw.Write([uint32]40)
                        $bw.Write([int32]$sz)
                        $bw.Write([int32]($sz * 2))
                        $bw.Write([uint16]1)
                        $bw.Write([uint16]32)
                        $bw.Write([uint32]0)
                        $bw.Write([uint32]$pxBytes)
                        $bw.Write([int32]0)
                        $bw.Write([int32]0)
                        $bw.Write([uint32]0)
                        $bw.Write([uint32]0)
                        for ($y = $sz - 1; $y -ge 0; $y--) {
                            for ($x = 0; $x -lt $sz; $x++) {
                                $c = $bmp.GetPixel($x, $y)
                                $bw.Write([byte]$c.B)
                                $bw.Write([byte]$c.G)
                                $bw.Write([byte]$c.R)
                                $bw.Write([byte]$c.A)
                            }
                        }
                    } finally {
                        $bw.Dispose()
                    }
                    $entries.Add($dib)
                }
            } finally {
                $bmp.Dispose()
            }
        }
    } finally {
        $src.Dispose()
    }

    Ensure-Dir (Split-Path -Parent $OutIcoPath)
    $fs = [System.IO.File]::Open($OutIcoPath, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write)
    $w = New-Object System.IO.BinaryWriter($fs)
    try {
        $w.Write([uint16]0)
        $w.Write([uint16]1)
        $w.Write([uint16]$sizes.Count)

        $offset = 6 + (16 * $sizes.Count)
        for ($i = 0; $i -lt $sizes.Count; $i++) {
            $sz = $sizes[$i]
            $data = $entries[$i]
            $dimByte = if ($sz -ge 256) { [byte]0 } else { [byte]$sz }
            $w.Write($dimByte)
            $w.Write($dimByte)
            $w.Write([byte]0)
            $w.Write([byte]0)
            $w.Write([uint16]1)
            $w.Write([uint16]32)
            $w.Write([uint32]$data.Length)
            $w.Write([uint32]$offset)
            $offset += $data.Length
        }
        foreach ($data in $entries) {
            $w.Write($data)
        }
    } finally {
        $w.Dispose()
        $fs.Dispose()
    }
    Write-Host "  [ICO generado] $OutIcoPath"
}

function Find-FirstExisting {
    param(
        [string[]]$Dirs,
        [string[]]$CandidateNames
    )
    foreach ($d in $Dirs) {
        if (-not (Test-Path -LiteralPath $d)) { continue }
        foreach ($n in $CandidateNames) {
            $p = Join-Path $d $n
            if (Test-Path -LiteralPath $p) {
                return $p
            }
        }
    }
    return $null
}

function Sync-WindowsIcons {
    param(
        [string]$SourceSubfolder,
        [string]$TargetDir,
        [hashtable]$Slots
    )
    $searchDirs = @(
        (Join-Path $IconsRoot $SourceSubfolder),
        (Join-Path $IconsRoot "icons png"),
        $IconsRoot
    ) | Select-Object -Unique

    Write-Host "=== Windows: $SourceSubfolder -> $TargetDir ==="
    Ensure-Dir $TargetDir

    foreach ($outFile in $Slots.Keys) {
        $aliases = $Slots[$outFile]
        $icoCandidates = $aliases | ForEach-Object { "$_.ico" }
        $pngCandidates = $aliases | ForEach-Object { "$_.png" }

        $foundIco = Find-FirstExisting -Dirs $searchDirs -CandidateNames $icoCandidates
        $destPath = Join-Path $TargetDir $outFile
        if ($foundIco) {
            if ($DryRun) {
                Write-Host "  [DryRun] Copy ICO: $foundIco -> $destPath"
            } else {
                Copy-Item -LiteralPath $foundIco -Destination $destPath -Force
                Write-Host "  [ICO copiado] $destPath"
            }
            continue
        }

        $foundPng = Find-FirstExisting -Dirs $searchDirs -CandidateNames $pngCandidates
        if ($foundPng) {
            Convert-PngToIco -PngPath $foundPng -OutIcoPath $destPath
        } else {
            Write-Host "  [Omitido] Sin fuente para $outFile"
        }
    }
}

Sync-WindowsIcons -SourceSubfolder "app" `
    -TargetDir (Join-Path $RepoRoot "assets\icons\app") `
    -Slots @{
        "app.ico"   = @("app", "burs")
        "setup.ico" = @("setup", "installer", "install")
        "unins.ico" = @("unins", "uninstall", "unistall", "uninstaller")
    }

Sync-WindowsIcons -SourceSubfolder "cli" `
    -TargetDir (Join-Path $RepoRoot "assets\icons\cli") `
    -Slots @{
        "cli.ico" = @("cli")
    }

Sync-WindowsIcons -SourceSubfolder "auto" `
    -TargetDir (Join-Path $RepoRoot "assets\icons\auto") `
    -Slots @{
        "auto.ico" = @("auto", "automatizer")
    }

Write-Host "`nSYNC_ICONS_COMPLETE"
