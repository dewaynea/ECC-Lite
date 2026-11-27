markdown
# ECC (Everything Claude Code) Minimal Project Setup

A lightweight automation script to install **[ECC (formerly Everything Claude Code)](https://github.com)** cleanly into your project without bloating your AI's context window.

Instead of installing all 280+ skills at once, this script installs the official Claude Code plugin and copies only the shared common rules alongside a single language pack into your project's local `.claude/rules/ecc/` folder.

## Prerequisites

* **Git** installed and available in your terminal.
* **Claude Code CLI** (`claude`) installed and authenticated.

## Usage

Run the command for your operating system directly inside your **project's root directory** (the top-level folder containing your `package.json`, `pyproject.toml`, `go.mod`, or `.git` directory).

> **Note:** Change `typescript` in the script below to match your project's primary language (e.g., `python`, `golang`, `rust`, or `java`).

### macOS / Linux (Bash / Zsh)

Save as `setup-ecc.sh`, make it executable (`chmod +x setup-ecc.sh`), and run `./setup-ecc.sh`, or paste directly into your terminal:

```bash
#!/usr/bin/env bash
set -e

LANG="typescript"
TMP_DIR=$(mktemp -d)

echo "1. Cloning official ECC repository..."
git clone --depth 1 https://github.com.git "$TMP_DIR/ECC"

echo "2. Installing Claude Code plugin..."
claude plugin marketplace add https://github.com
claude plugin install ecc@ecc

echo "3. Copying common rules and $LANG pack to project..."
mkdir -p .claude/rules/ecc
cp -R "$TMP_DIR/ECC/rules/common" .claude/rules/ecc/
cp -R "$TMP_DIR/ECC/rules/$LANG" .claude/rules/ecc/

echo "4. Cleaning up temporary clone..."
rm -rf "$TMP_DIR"

echo "Done! ECC is installed with $LANG rules."
```

### Windows (PowerShell)

Save as `setup-ecc.ps1` and run `.\setup-ecc.ps1`, or paste directly into PowerShell:

```powershell
$ErrorActionPreference = "Stop"
$Lang = "typescript"
$TmpDir = Join-Path $env:TEMP ("ecc-" + [guid]::NewGuid().ToString())

Write-Host "1. Cloning official ECC repository..."
git clone --depth 1 https://github.com.git "$TmpDir\ECC"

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
```

## Important Notes

* **Security:** Always clone and install exclusively from the official `affaan-m/ECC` repository. Fake mirrors may contain malicious code.
* **Avoid Stacking:** Do not mix this plugin installation with full manual installation scripts (`install.sh --profile full`), as duplicate configurations waste context tokens.
* **Git Ignore (Optional):** If you prefer not to commit these rules to your shared repository, add `.claude/rules/ecc/` to your `.gitignore` file.
* **Interactive Fallback:** If your version of the Claude CLI requires interactive slash commands for plugins, launch `claude` in your project folder and run:
  ```text
  /plugin marketplace add https://github.com
  /plugin install ecc@ecc
  ```

## Credits & Sources

* **ECC Framework & Repository:** Created and maintained by **Affaan Mustafa** (`affaan-m`) under the MIT License.
  * GitHub Repository: [://github.com](https://github.com)
  * Official Site: [ecc.tools](https://ecc.tools)
  * Creator Website: [affaanmustafa.com](https://affaanmustafa.com)
* **3-Step Low-Footprint Methodology:** Adapted from the walkthrough *"ECC Hit 235,000 Stars in 6 Months — I Installed It to See Why"* by **Hyperautomation Labs**.
  * YouTube Video: [Watch on YouTube](https://youtube.com)
