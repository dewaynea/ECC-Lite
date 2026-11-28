# ECC-Lite setup: installs the ECC plugin from the ecc-lite marketplace
# and copies the common rules plus one language pack into this project.
#
# Usage:  .\setup-ecc.ps1 [-Lang python] [-HookProfile standard] [-HooksEnabled true] [-NoAutoInstall]
#   or:   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/dewaynea/ECC-Lite/main/setup-ecc.ps1))) -Lang python
param(
    [string]$Lang = "typescript",
    [ValidateSet("minimal", "standard", "strict")]
    [string]$HookProfile = $(if ($env:ECC_HOOK_PROFILE) { $env:ECC_HOOK_PROFILE } else { "standard" }),
    [ValidateSet("true", "false")]
    [string]$HooksEnabled = $(if ($env:ECC_HOOKS_ENABLED) { $env:ECC_HOOKS_ENABLED } else { "true" }),
    [switch]$NoAutoInstall
)

$ErrorActionPreference = "Stop"
$EccRepo = "https://github.com/affaan-m/ECC"
$Marketplace = "dewaynea/ECC-Lite"
$PluginId = "ecc@ecc-lite"
$LocalBin = Join-Path $HOME ".local\bin"
$TmpDir = Join-Path $env:TEMP ("ecc-" + [guid]::NewGuid().ToString())

if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Write-Error "git is required but not installed." }

# --- 0. Make sure the Claude Code CLI is available ---------------------------
function Use-LocalBin {
    if (($env:PATH -split ';') -notcontains $LocalBin) { $env:PATH = "$LocalBin;$env:PATH" }
}
$PathFixed = $false
if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    if (Test-Path (Join-Path $LocalBin "claude.exe")) {
        Use-LocalBin; $PathFixed = $true
    }
    elseif ($NoAutoInstall -or $env:ECC_NO_AUTO_INSTALL -eq "1") {
        Write-Error "Claude Code ('claude') isn't installed. Install it with: irm https://claude.ai/install.ps1 | iex"
    }
    else {
        Write-Host "0. Claude Code CLI not found. Installing it with the official installer..."
        Invoke-RestMethod https://claude.ai/install.ps1 | Invoke-Expression
        Use-LocalBin; $PathFixed = $true
    }
}
if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Error "Claude Code still can't be found after installing. Run 'claude doctor' or see https://code.claude.com/docs/en/setup"
}
Write-Host "   Using $((Get-Command claude).Source) ($(claude --version))"

try {
    # --- 1. Fetch ECC rules --------------------------------------------------
    Write-Host "1. Cloning official ECC repository..."
    git clone -q --depth 1 $EccRepo "$TmpDir\ECC"
    if ($LASTEXITCODE -ne 0) { throw "git clone failed" }

    if (-not (Test-Path "$TmpDir\ECC\rules\$Lang")) {
        $available = (Get-ChildItem "$TmpDir\ECC\rules" -Directory | Where-Object Name -ne "common").Name -join " "
        throw "Unknown language pack: $Lang. Available: $available"
    }

    # --- 2. Install the plugin (with its options set explicitly) -------------
    Write-Host "2. Installing Claude Code plugin $PluginId (project scope)..."
    claude plugin marketplace add $Marketplace *> $null
    if ($LASTEXITCODE -ne 0) { claude plugin marketplace update ecc-lite *> $null }
    claude plugin install $PluginId --scope project --config "hooks_enabled=$HooksEnabled" --config "hook_profile=$HookProfile"
    if ($LASTEXITCODE -ne 0) { throw "plugin install failed" }

    # --- 3. Copy rules -------------------------------------------------------
    Write-Host "3. Copying common rules and $Lang pack to .claude\rules\ecc\ ..."
    New-Item -ItemType Directory -Force -Path ".claude\rules\ecc" | Out-Null
    Copy-Item -Recurse -Force "$TmpDir\ECC\rules\common", "$TmpDir\ECC\rules\$Lang" ".claude\rules\ecc\"
}
finally {
    if (Test-Path $TmpDir) { Remove-Item -Recurse -Force $TmpDir }
}

Write-Host @"

Done! ECC is installed with $Lang rules.

Plugin options (saved in ~\.claude\settings.json under pluginConfigs."$PluginId"):
  hooks_enabled = $HooksEnabled   run ECC's lifecycle, quality and safety hooks
  hook_profile  = $HookProfile   minimal | standard | strict
To change them, re-run with e.g. -HookProfile strict, or run:
  claude plugin configure $PluginId

Load the plugin:
  Terminal:       restart 'claude', or run /reload-plugins in an open session
  VS Code:        Ctrl+Shift+P -> "Developer: Reload Window"
  Desktop app:    start a new session
"@

if ($PathFixed) {
    $userPath = [Environment]::GetEnvironmentVariable("PATH", "User")
    if (($userPath -split ';') -notcontains $LocalBin) {
        Write-Host @"

Note: '$LocalBin' isn't on your PATH in new terminals yet. Add it once with:
  [Environment]::SetEnvironmentVariable("PATH", "$LocalBin;" + [Environment]::GetEnvironmentVariable("PATH", "User"), "User")
"@
    }
}
