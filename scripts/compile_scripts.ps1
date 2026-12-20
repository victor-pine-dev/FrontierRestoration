<#
.SYNOPSIS
    Copies Frontier Restoration Papyrus (.psc) scripts to Starfield and compiles all 5 to .pex.
.EXAMPLE
    .\scripts\compile_scripts.ps1
    .\scripts\compile_scripts.ps1 -StarfieldPath "D:\SteamLibrary\steamapps\common\Starfield"
#>
[CmdletBinding()]
param(
    [string]$StarfieldPath = ""
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$SourceDir = Join-Path $RepoRoot "scripts\Source\User"

if ([string]::IsNullOrWhiteSpace($StarfieldPath)) {
    $candidates = @(
        "D:\SteamLibrary\steamapps\common\Starfield",
        "C:\Program Files (x86)\Steam\steamapps\common\Starfield",
        "C:\Program Files\Steam\steamapps\common\Starfield",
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

$CompilerDir = Join-Path $StarfieldPath "Tools\Papyrus Compiler"
$CompilerExe = Join-Path $CompilerDir "PapyrusCompiler.exe"
$DataSourceDir = Join-Path $StarfieldPath "Data\Scripts\Source"
$DataOutDir = Join-Path $StarfieldPath "Data\Scripts"
$FlagsFile = Join-Path $DataSourceDir "Starfield_Papyrus_Flags.flg"

if (-not (Test-Path $CompilerExe)) {
    throw "PapyrusCompiler.exe not found at $CompilerExe"
}
if (-not (Test-Path $FlagsFile)) {
    throw "Starfield_Papyrus_Flags.flg not found at $FlagsFile"
}

if (-not (Test-Path $DataOutDir)) {
    New-Item -ItemType Directory -Path $DataOutDir -Force | Out-Null
}

# Deploy latest .psc files first
$Scripts = @(
    "FR_ModuleSpawnerScript",
    "FR_ManagerQuestScript",
    "FR_SiteConsoleScript",
    "FR_RelayEffectScript",
    "FR_CommandSlateEffectScript"
)

foreach ($name in $Scripts) {
    $src = Join-Path $SourceDir "$name.psc"
    Copy-Item -Path $src -Destination (Join-Path $DataSourceDir "$name.psc") -Force
}

Push-Location $CompilerDir
try {
    foreach ($name in $Scripts) {
        Write-Host "`n=== Compiling $name ==="
        $pscPath = Join-Path $DataSourceDir "$name.psc"
        & $CompilerExe $pscPath "-f=$FlagsFile" "-i=$DataSourceDir" "-o=$DataOutDir" "-ignorecwd"
        if ($LASTEXITCODE -ne 0) {
            throw "Compilation failed for $name (exit code $LASTEXITCODE)"
        }
    }
}
finally {
    Pop-Location
}

Write-Host "`nAll 5 scripts compiled cleanly into $DataOutDir!"
