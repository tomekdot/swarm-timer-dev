$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Path

$Output = "swarm-timer.op"

$stage = Join-Path $root '.stage'
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Path $stage | Out-Null

# Script files live in src/ subfolders. The .op package stays flat.
$srcDir = Join-Path $root 'src'
if (Test-Path $srcDir) {
    Get-ChildItem $srcDir -Recurse -File | ForEach-Object {
        Copy-Item $_.FullName -Destination $stage -Force
    }
}

foreach ($item in @('info.toml', 'README.md', 'CHANGELOG.md')) {
    $src = Join-Path $root $item
    if (Test-Path $src) {
        Copy-Item $src -Destination $stage -Force
    }
}

$zipPath = Join-Path $root $Output
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::CreateFromDirectory($stage, $zipPath)

Remove-Item $stage -Recurse -Force
Write-Host "Created $zipPath"
