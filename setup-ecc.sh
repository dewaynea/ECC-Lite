#!/usr/bin/env bash
# ECC-Lite setup: installs the ECC plugin from the ecc-lite marketplace
# and copies the common rules plus one language pack into this project.
# Usage: ./setup-ecc.sh [language]   (default: typescript)
set -euo pipefail

ECC_LANG="${1:-typescript}"
ECC_REPO="https://github.com/affaan-m/ECC"
MARKETPLACE="dewaynea/ECC-Lite"

# Find the Claude Code CLI (the native installer puts it in ~/.local/bin,
# which isn't always on PATH in non-interactive shells like `curl | bash`).
if ! command -v claude >/dev/null 2>&1 && [ -x "$HOME/.local/bin/claude" ]; then
  export PATH="$HOME/.local/bin:$PATH"
fi
if ! command -v claude >/dev/null 2>&1; then
  echo "Error: the Claude Code CLI ('claude') isn't installed or isn't on your PATH." >&2
  echo "Install it:   curl -fsSL https://claude.ai/install.sh | bash" >&2
  echo "Then check:   claude --version   (open a new terminal first)" >&2
  echo "Then re-run this script." >&2
  exit 1
fi
command -v git >/dev/null 2>&1 || { echo "Error: git is required but not installed." >&2; exit 1; }

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

echo "1. Cloning official ECC repository..."
git clone -q --depth 1 "$ECC_REPO" "$TMP_DIR/ECC"

if [ ! -d "$TMP_DIR/ECC/rules/$ECC_LANG" ]; then
  echo "Unknown language pack: $ECC_LANG" >&2
  echo "Available: $(ls "$TMP_DIR/ECC/rules" | grep -v -e common -e README | tr '\n' ' ')" >&2
  exit 1
fi

echo "2. Installing Claude Code plugin (project scope)..."
claude plugin marketplace add "$MARKETPLACE" || true
claude plugin install ecc@ecc-lite --scope project

echo "3. Copying common rules and $ECC_LANG pack to project..."
mkdir -p .claude/rules/ecc
cp -R "$TMP_DIR/ECC/rules/common" "$TMP_DIR/ECC/rules/$ECC_LANG" .claude/rules/ecc/

echo "Done! ECC is installed with $ECC_LANG rules. Restart claude or run /reload-plugins."
