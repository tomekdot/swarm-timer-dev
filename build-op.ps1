$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Path

$Output = "swarm-timer.op"

$items = @(
    'Main.as',
    'State.as',
    'Settings.as',
    'Theme.as',
    'Tasks.as',
    'Timer.as',
    'UI_Overlay.as',
    'StatsUI.as',
    'Icons.as',
    'info.toml',
    'README.md',
    'CHANGELOG.md'
)

$stage = Join-Path $root '.stage'
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Path $stage | Out-Null

foreach ($item in $items) {
    $src = Join-Path $root $item
    if (Test-Path $src) {
        Copy-Item $src -Destination $stage -Recurse -Force
    }
}

$zipPath = Join-Path $root $Output
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::CreateFromDirectory($stage, $zipPath)

Remove-Item $stage -Recurse -Force
Write-Host "Created $zipPath"
