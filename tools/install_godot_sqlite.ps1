<#
.SYNOPSIS
    Reproduzierbare Installation und Pruefung der SQLite-GDExtension (2shady4u/godot-sqlite v4.9) fuer ECHOES (Godot 4.7.2).

.DESCRIPTION
    Laedt das offizielle Release v4.9 (MIT-Lizenz, compatibility_minimum = 4.7) von GitHub herunter
    und installiert die benoetigten nativen Bibliotheken nach addons/godot-sqlite/bin/.

.PARAMETER CheckOnly
    Prueft lediglich, ob die erforderlichen Windows-x86_64-Bibliotheken vorhanden sind.

.PARAMETER AllPlatforms
    Installiert saemtliche Plattform-Binaries aus dem Release statt nur Windows x86_64.

.PARAMETER Force
    Erzwingt erneuten Download und Neuinstallation.
#>
param(
    [switch]$CheckOnly,
    [switch]$AllPlatforms,
    [switch]$Force
)

$ErrorActionPreference = "Stop"
$Version = "v4.9"
$DownloadUrl = "https://github.com/2shady4u/godot-sqlite/releases/download/$Version/addons.zip"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$AddonDir = Join-Path $RepoRoot "addons\godot-sqlite"
$BinDir = Join-Path $AddonDir "bin"
$RequiredWinFiles = @(
    "libgdsqlite.windows.template_debug.x86_64.dll",
    "libgdsqlite.windows.template_release.x86_64.dll"
)

function Test-WinBinaries {
    foreach ($f in $RequiredWinFiles) {
        $p = Join-Path $BinDir $f
        if (-not (Test-Path $p) -or ((Get-Item $p).Length -lt 100000)) {
            return $false
        }
    }
    return $true
}

if ($CheckOnly) {
    if (Test-WinBinaries) {
        Write-Host "[OK] godot-sqlite $Version Windows x86_64 binaries are installed in $BinDir"
        exit 0
    } else {
        Write-Error "[MISSING] godot-sqlite $Version binaries missing in $BinDir. Run: .\tools\install_godot_sqlite.ps1"
        exit 1
    }
}

if ((Test-WinBinaries) -and (-not $Force)) {
    Write-Host "[OK] godot-sqlite $Version binaries already installed. Use -Force to reinstall."
    exit 0
}

$TempZip = Join-Path $env:TEMP "echoes-godot-sqlite-$Version.zip"
$TempExtract = Join-Path $env:TEMP "echoes-godot-sqlite-$Version-extract"

if (Test-Path $TempExtract) { Remove-Item -Recurse -Force $TempExtract }
New-Item -ItemType Directory -Force -Path $BinDir | Out-Null

Write-Host "[ECHOES] Downloading godot-sqlite $Version from $DownloadUrl ..."
if (Get-Command curl.exe -ErrorAction SilentlyContinue) {
    & curl.exe -fL --retry 3 $DownloadUrl -o $TempZip
    if ($LASTEXITCODE -ne 0) { throw "curl.exe failed with exit code $LASTEXITCODE" }
} else {
    $ProgressPreference = "SilentlyContinue"
    Invoke-WebRequest -Uri $DownloadUrl -OutFile $TempZip
}

Write-Host "[ECHOES] Extracting archive ..."
Expand-Archive -Path $TempZip -DestinationPath $TempExtract -Force

$ExtractedBin = Join-Path $TempExtract "addons\godot-sqlite\bin"
if (-not (Test-Path $ExtractedBin)) {
    throw "Unexpected archive layout: missing addons/godot-sqlite/bin"
}

if ($AllPlatforms) {
    Copy-Item -Path "$ExtractedBin\*" -Destination $BinDir -Recurse -Force
} else {
    foreach ($f in $RequiredWinFiles) {
        Copy-Item -Path (Join-Path $ExtractedBin $f) -Destination (Join-Path $BinDir $f) -Force
    }
    $marker = Join-Path $ExtractedBin "binaries_here.txt"
    if (Test-Path $marker) { Copy-Item -Path $marker -Destination $BinDir -Force }
}

Remove-Item -Recurse -Force $TempExtract -ErrorAction SilentlyContinue
Remove-Item -Force $TempZip -ErrorAction SilentlyContinue

if (Test-WinBinaries) {
    Write-Host "[OK] godot-sqlite $Version successfully installed to $BinDir"
    exit 0
} else {
    throw "Installation completed, but required Windows x86_64 binaries were not verified."
}
