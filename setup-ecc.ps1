$ErrorActionPreference = "Stop"
$Lang = "typescript"
$TmpDir = Join-Path $env:TEMP ("ecc-" + [guid]::NewGuid().ToString())

Write-Host "1. Cloning official ECC repository..."
git clone --depth 1 https://github.com "$TmpDir\ECC"

Write-Host "2. Installing Claude Code plugin..."
claude plugin marketplace add https://github.com
claude plugin install ecc@ecc

Write-Host "3. Copying common rules and $Lang pack to project..."
New-Item -ItemType Directory -Force -Path ".claude\rules\ecc" | Out-Null
Copy-Item -Recurse "$TmpDir\ECC\rules\common" ".claude\rules\ecc\"
Copy-Item -Recurse "$TmpDir\ECC\rules\$Lang" ".claude\rules\ecc\"

Write-Host "4. Cleaning up temporary clone..."
Remove-Item -Recurse -Force $TmpDir

Write-Host "Done! ECC is installed with $Lang rules."
