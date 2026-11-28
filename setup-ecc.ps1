# ECC-Lite setup: installs the ECC plugin from the ecc-lite marketplace
# and copies the common rules plus one language pack into this project.
# Usage: .\setup-ecc.ps1 [-Lang python]   (default: typescript)
param([string]$Lang = "typescript")

$ErrorActionPreference = "Stop"
$EccRepo = "https://github.com/affaan-m/ECC"
$Marketplace = "dewaynea/ECC-Lite"
$TmpDir = Join-Path $env:TEMP ("ecc-" + [guid]::NewGuid().ToString())

if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    $localClaude = Join-Path $HOME ".local\bin"
    if (Test-Path (Join-Path $localClaude "claude.exe")) { $env:PATH = "$localClaude;$env:PATH" }
}
if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Error "The Claude Code CLI ('claude') isn't installed or isn't on your PATH. Install it with: irm https://claude.ai/install.ps1 | iex   then open a new terminal, check 'claude --version', and re-run this script."
    exit 1
}
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Write-Error "git is required but not installed."; exit 1 }

try {
    Write-Host "1. Cloning official ECC repository..."
    git clone -q --depth 1 $EccRepo "$TmpDir\ECC"
    if ($LASTEXITCODE -ne 0) { throw "git clone failed" }

    if (-not (Test-Path "$TmpDir\ECC\rules\$Lang")) {
        $available = (Get-ChildItem "$TmpDir\ECC\rules" -Directory | Where-Object Name -ne "common").Name -join " "
        throw "Unknown language pack: $Lang. Available: $available"
    }

    Write-Host "2. Installing Claude Code plugin (project scope)..."
    claude plugin marketplace add $Marketplace
    claude plugin install ecc@ecc-lite --scope project
    if ($LASTEXITCODE -ne 0) { throw "plugin install failed" }

    Write-Host "3. Copying common rules and $Lang pack to project..."
    New-Item -ItemType Directory -Force -Path ".claude\rules\ecc" | Out-Null
    Copy-Item -Recurse -Force "$TmpDir\ECC\rules\common", "$TmpDir\ECC\rules\$Lang" ".claude\rules\ecc\"

    Write-Host "Done! ECC is installed with $Lang rules. Restart claude or run /reload-plugins."
}
finally {
    if (Test-Path $TmpDir) { Remove-Item -Recurse -Force $TmpDir }
}
