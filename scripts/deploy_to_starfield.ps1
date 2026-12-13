<#
.SYNOPSIS
    Deploys Frontier Restoration Papyrus (.psc) scripts into your Steam Starfield Data folder.
.EXAMPLE
    .\scripts\deploy_to_starfield.ps1
    .\scripts\deploy_to_starfield.ps1 -StarfieldPath "D:\SteamLibrary\steamapps\common\Starfield"
    .\scripts\deploy_to_starfield.ps1 -DryRun
#>
[CmdletBinding()]
param(
    [string]$StarfieldPath = "",
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$SourceDir = Join-Path $RepoRoot "scripts\Source\User"

if (-not (Test-Path $SourceDir)) {
    throw "Source script directory not found: $SourceDir"
}

if ([string]::IsNullOrWhiteSpace($StarfieldPath)) {
    $candidates = @(
        "C:\Program Files (x86)\Steam\steamapps\common\Starfield",
        "C:\Program Files\Steam\steamapps\common\Starfield",
        "D:\SteamLibrary\steamapps\common\Starfield",
        "E:\SteamLibrary\steamapps\common\Starfield"
    )
    foreach ($candidate in $candidates) {
        if (Test-Path (Join-Path $candidate "Starfield.exe")) {
            $StarfieldPath = $candidate
            break
        }
    }
}

if ([string]::IsNullOrWhiteSpace($StarfieldPath) -or -not (Test-Path $StarfieldPath)) {
    throw "Could not auto-detect Starfield directory. Pass -StarfieldPath 'X:\path\to\Starfield'."
}

$TargetDir = Join-Path $StarfieldPath "Data\Scripts\Source\User"
$Scripts = Get-ChildItem -Path $SourceDir -Filter "*.psc" -File

if ($Scripts.Count -eq 0) {
    throw "No .psc files found in $SourceDir"
}

Write-Host "Source : $SourceDir"
Write-Host "Target : $TargetDir"

if ($DryRun) {
    Write-Host "[DryRun] Would create target directory if missing and copy $($Scripts.Count) script(s):"
    foreach ($s in $Scripts) {
        Write-Host "  - $($s.Name)"
    }
    exit 0
}

if (-not (Test-Path $TargetDir)) {
    New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
}

foreach ($s in $Scripts) {
    Copy-Item -Path $s.FullName -Destination (Join-Path $TargetDir $s.Name) -Force
    Write-Host "Copied $($s.Name)"
}

Write-Host "`nDone! Open Starfield Creation Kit and compile via Gameplay -> Compile Papyrus Scripts."
