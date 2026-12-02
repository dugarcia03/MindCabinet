# Builds MindCabinet for Windows (release) and packages a portable .zip.
#
# Usage (from the project root, in PowerShell):
#   .\scripts\build_portable.ps1
#
# Output:
#   dist\MindCabinet-portable-win-x64-<version>.zip
#
# The resulting folder/zip is fully portable: unzip anywhere and run
# mind_cabinet.exe. Keep the .exe together with its DLLs and the data\ folder.
# (User data such as the library and cached images is stored in the user's
#  %APPDATA% profile, not next to the executable.)

$ErrorActionPreference = 'Stop'

# Resolve project root (parent of this script's folder).
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

Write-Host '==> flutter pub get' -ForegroundColor Cyan
flutter pub get

Write-Host '==> flutter build windows --release' -ForegroundColor Cyan
flutter build windows --release

$releaseDir = Join-Path $root 'build\windows\x64\runner\Release'
if (-not (Test-Path $releaseDir)) {
    throw "No se encontró la carpeta de release: $releaseDir"
}

# Read version from pubspec.yaml (the part before '+').
$version = '1.0.0'
$pubspec = Join-Path $root 'pubspec.yaml'
if (Test-Path $pubspec) {
    $line = Select-String -Path $pubspec -Pattern '^version:\s*(.+)$' | Select-Object -First 1
    if ($line) {
        $raw = $line.Matches[0].Groups[1].Value.Trim()
        $version = ($raw -split '\+')[0]
    }
}

$distDir = Join-Path $root 'dist'
New-Item -ItemType Directory -Force -Path $distDir | Out-Null

$zipName = "MindCabinet-portable-win-x64-$version.zip"
$zipPath = Join-Path $distDir $zipName
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }

Write-Host "==> Comprimiendo a dist\$zipName" -ForegroundColor Cyan
Compress-Archive -Path (Join-Path $releaseDir '*') -DestinationPath $zipPath

Write-Host ''
Write-Host "LISTO. Portable creado en:" -ForegroundColor Green
Write-Host "  $zipPath"
Write-Host ''
Write-Host "Para usarlo: descomprime el .zip y ejecuta mind_cabinet.exe."
