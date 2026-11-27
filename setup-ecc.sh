#!/usr/bin/env bash
set -e

LANG="typescript"
TMP_DIR=$(mktemp -d)

echo "1. Cloning official ECC repository..."
git clone --depth 1 https://github.com "$TMP_DIR/ECC"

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
