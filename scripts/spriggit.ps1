<#
.SYNOPSIS
    Spriggit YAML <-> Starfield .esm round-trip helper for FrontierRestoration (Windows PowerShell).
.EXAMPLE
    .\scripts\spriggit.ps1 serialize
    .\scripts\spriggit.ps1 build
    .\scripts\spriggit.ps1 deploy
    .\scripts\spriggit.ps1 build -Compile -StarfieldPath "D:\SteamLibrary\steamapps\common\Starfield"
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateSet("serialize", "deserialize", "build", "deploy")]
    [string]$Command = "build",

    [string]$StarfieldPath = "",

    [switch]$Compile
)

$ErrorActionPreference = "Stop"

$RepoRoot       = Split-Path -Parent $PSScriptRoot
$SpriggitVer    = "0.41.0"
$PkgName        = "Spriggit.Yaml.Starfield"
$ToolsDir       = Join-Path $RepoRoot ".tools"
$SpriggitDir    = Join-Path $ToolsDir "spriggit"
$LocalDotnetDir = Join-Path $ToolsDir "dotnet"
$PluginYaml     = Join-Path $RepoRoot "plugin\FrontierRestoration.esm"
$BuildOut       = Join-Path $ToolsDir "build\FrontierRestoration.esm"

# Resolve Starfield root & Data directory
$StarfieldData = ""
if (-not [string]::IsNullOrWhiteSpace($StarfieldPath)) {
    $StarfieldData = Join-Path $StarfieldPath "Data"
}
elseif (-not [string]::IsNullOrWhiteSpace($env:STARFIELD_DATA)) {
    $StarfieldData = $env:STARFIELD_DATA
    $StarfieldPath = Split-Path -Parent $StarfieldData
}
else {
    $candidates = @(
        "D:\SteamLibrary\steamapps\common\Starfield",
        "C:\Program Files (x86)\Steam\steamapps\common\Starfield",
        "C:\Program Files\Steam\steamapps\common\Starfield",
        "E:\SteamLibrary\steamapps\common\Starfield"
    )
    foreach ($candidate in $candidates) {
        if (Test-Path (Join-Path $candidate "Starfield.exe")) {
            $StarfieldPath = $candidate
            $StarfieldData = Join-Path $candidate "Data"
            break
        }
    }
}

if ([string]::IsNullOrWhiteSpace($StarfieldData) -or -not (Test-Path $StarfieldData)) {
    throw "Could not auto-detect Starfield Data directory. Pass -StarfieldPath 'X:\path\to\Starfield' or set STARFIELD_DATA."
}

$GameEsm = Join-Path $StarfieldData "FrontierRestoration.esm"

function Test-Dotnet10Sdk {
    param([string]$DotnetExe)
    if ([string]::IsNullOrWhiteSpace($DotnetExe) -or -not (Test-Path $DotnetExe)) {
        return $false
    }
    try {
        $sdks = & $DotnetExe --list-sdks 2>$null
        return [bool]($sdks | Where-Object { $_ -match '^10\.' })
    }
    catch {
        return $false
    }
}

function Find-SpriggitExe {
    $direct = Join-Path $SpriggitDir "Spriggit.CLI.exe"
    if (Test-Path $direct) {
        return $direct
    }
    if (Test-Path $SpriggitDir) {
        $found = Get-ChildItem -Path $SpriggitDir -Filter "Spriggit.CLI.exe" -File -Recurse | Select-Object -First 1
        if ($found) {
            return $found.FullName
        }
    }
    return $null
}

function Ensure-Deps {
    if (-not (Test-Path $ToolsDir)) {
        New-Item -ItemType Directory -Path $ToolsDir -Force | Out-Null
    }

    # Locate an existing .NET 10 SDK (system may only have .NET 8/9)
    $dotnetDir = $null
    $dotnetCandidates = @()
    if (-not [string]::IsNullOrWhiteSpace($env:DOTNET_ROOT)) {
        $dotnetCandidates += $env:DOTNET_ROOT
    }
    $dotnetCandidates += $LocalDotnetDir
    if (-not [string]::IsNullOrWhiteSpace($env:USERPROFILE)) {
        $dotnetCandidates += (Join-Path $env:USERPROFILE ".dotnet")
    }
    $pathDotnet = Get-Command dotnet -ErrorAction SilentlyContinue
    if ($pathDotnet -and $pathDotnet.Source) {
        $dotnetCandidates += (Split-Path -Parent $pathDotnet.Source)
    }

    foreach ($dir in $dotnetCandidates) {
        if ([string]::IsNullOrWhiteSpace($dir)) { continue }
        $exe = Join-Path $dir "dotnet.exe"
        if (Test-Dotnet10Sdk -DotnetExe $exe) {
            $dotnetDir = $dir
            break
        }
    }

    if (-not $dotnetDir) {
        Write-Host "Installing .NET 10.0 SDK into $LocalDotnetDir..."
        $installerPath = Join-Path $ToolsDir "dotnet-install.ps1"
        Invoke-WebRequest -Uri "https://dot.net/v1/dotnet-install.ps1" -OutFile $installerPath -UseBasicParsing
        & $installerPath -Channel 10.0 -InstallDir $LocalDotnetDir
        $dotnetDir = $LocalDotnetDir
    }

    $env:DOTNET_ROOT = $dotnetDir
    $env:DOTNET_MULTILEVEL_LOOKUP = "0"
    if ($env:PATH -notlike "$dotnetDir;*") {
        $env:PATH = "$dotnetDir;$env:PATH"
    }

    $exePath = Find-SpriggitExe
    if (-not $exePath) {
        Write-Host "Downloading Spriggit Windows CLI v$SpriggitVer..."
        New-Item -ItemType Directory -Path $SpriggitDir -Force | Out-Null
        $tmpZip = Join-Path $ToolsDir "SpriggitCLI.zip"
        $url = "https://github.com/Mutagen-Modding/Spriggit/releases/download/$SpriggitVer/SpriggitCLI.zip"
        Invoke-WebRequest -Uri $url -OutFile $tmpZip -UseBasicParsing
        Expand-Archive -Path $tmpZip -DestinationPath $SpriggitDir -Force
        Remove-Item -Path $tmpZip -Force
        $exePath = Find-SpriggitExe
        if (-not $exePath) {
            throw "Spriggit.CLI.exe not found inside $SpriggitDir after extracting $url."
        }
    }

    return $exePath
}

$SpriggitBin = Ensure-Deps

switch ($Command) {
    "serialize" {
        if (-not (Test-Path $PluginYaml)) {
            New-Item -ItemType Directory -Path $PluginYaml -Force | Out-Null
        }
        & $SpriggitBin serialize `
            -i $GameEsm `
            -o $PluginYaml `
            -g Starfield `
            -p $PkgName `
            -v $SpriggitVer `
            -d $StarfieldData `
            -c
        if ($LASTEXITCODE -ne 0) {
            throw "Spriggit serialize failed (exit code $LASTEXITCODE)."
        }
        Write-Host "Serialized $GameEsm -> $PluginYaml"
    }
    { $_ -in @("deserialize", "build", "deploy") } {
        $buildDir = Split-Path -Parent $BuildOut
        if (-not (Test-Path $buildDir)) {
            New-Item -ItemType Directory -Path $buildDir -Force | Out-Null
        }
        & $SpriggitBin deserialize `
            -i $PluginYaml `
            -o $BuildOut `
            -d $StarfieldData
        if ($LASTEXITCODE -ne 0) {
            throw "Spriggit deserialize failed (exit code $LASTEXITCODE)."
        }
        Write-Host "Built $BuildOut"

        try {
            Copy-Item -Path $BuildOut -Destination $GameEsm -Force
            Write-Host "Deployed to $GameEsm"
        }
        catch {
            Write-Warning "Could not overwrite $GameEsm (close Starfield / Creation Kit and re-run)."
            exit 2
        }

        if ($Command -eq "deploy" -or $Compile) {
            $compileScript = Join-Path $PSScriptRoot "compile_scripts.ps1"
            & $compileScript -StarfieldPath $StarfieldPath
        }
    }
}
