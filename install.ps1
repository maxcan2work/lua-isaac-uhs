param(
    [string]$GamePath = "D:\SteamLibrary\steamapps\common\The Binding of Isaac Rebirth"
)

$ErrorActionPreference = "Stop"

$source = $PSScriptRoot
$modsPath = Join-Path $GamePath "mods"
$target = Join-Path $modsPath "ultra hard streak"

if (-not (Test-Path -LiteralPath $modsPath)) {
    throw "Isaac mods directory was not found: $modsPath"
}

New-Item -ItemType Directory -Path $target -Force | Out-Null

$files = @(
    "main.lua",
    "metadata.xml"
)

foreach ($file in $files) {
    Copy-Item -LiteralPath (Join-Path $source $file) -Destination (Join-Path $target $file) -Force
}

$resourcesSource = Join-Path $source "resources"
$resourcesTarget = Join-Path $target "resources"

New-Item -ItemType Directory -Path $resourcesTarget -Force | Out-Null

Get-ChildItem -LiteralPath $resourcesSource | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination $resourcesTarget -Recurse -Force
}

Write-Host "Installed Ultra Hard Streak to: $target"
