#!/usr/bin/env bash
# ECC-Lite setup: installs the ECC plugin from the ecc-lite marketplace
# and copies the common rules plus one language pack into this project.
#
# Usage:   ./setup-ecc.sh [language]            (default: typescript)
#   or:    curl -fsSL https://raw.githubusercontent.com/dewaynea/ECC-Lite/main/setup-ecc.sh | bash -s python
#
# Optional environment variables:
#   ECC_HOOK_PROFILE=minimal|standard|strict   (default: standard)
#   ECC_HOOKS_ENABLED=true|false               (default: true)
#   ECC_NO_AUTO_INSTALL=1                      don't install Claude Code automatically
set -euo pipefail

ECC_LANG="${1:-typescript}"
ECC_REPO="https://github.com/affaan-m/ECC"
MARKETPLACE="dewaynea/ECC-Lite"
PLUGIN_ID="ecc@ecc-lite"
HOOK_PROFILE="${ECC_HOOK_PROFILE:-standard}"
HOOKS_ENABLED="${ECC_HOOKS_ENABLED:-true}"
LOCAL_BIN="$HOME/.local/bin"

case "$HOOK_PROFILE" in minimal|standard|strict) ;; *)
  echo "Error: ECC_HOOK_PROFILE must be minimal, standard or strict (got '$HOOK_PROFILE')." >&2; exit 1 ;; esac
case "$HOOKS_ENABLED" in true|false) ;; *)
  echo "Error: ECC_HOOKS_ENABLED must be true or false (got '$HOOKS_ENABLED')." >&2; exit 1 ;; esac

command -v git >/dev/null 2>&1 || { echo "Error: git is required but not installed." >&2; exit 1; }

# --- 0. Make sure the Claude Code CLI is available ---------------------------
# The native installer puts `claude` in ~/.local/bin, which is often missing
# from PATH in a fresh or non-interactive shell (such as `curl | bash`).
use_local_bin() {
  case ":$PATH:" in *":$LOCAL_BIN:"*) ;; *) export PATH="$LOCAL_BIN:$PATH" ;; esac
}

PATH_FIXED=0
if ! command -v claude >/dev/null 2>&1; then
  if [ -x "$LOCAL_BIN/claude" ]; then
    use_local_bin; PATH_FIXED=1
  elif [ "${ECC_NO_AUTO_INSTALL:-0}" = "1" ]; then
    echo "Error: Claude Code ('claude') isn't installed." >&2
    echo "Install it with:  curl -fsSL https://claude.ai/install.sh | bash" >&2
    exit 1
  else
    echo "0. Claude Code CLI not found. Installing it with the official installer..."
    curl -fsSL https://claude.ai/install.sh | bash
    use_local_bin; PATH_FIXED=1
  fi
fi
if ! command -v claude >/dev/null 2>&1; then
  echo "Error: Claude Code still can't be found after installing. Run 'claude doctor' or see https://code.claude.com/docs/en/setup" >&2
  exit 1
fi
echo "   Using $(command -v claude) ($(claude --version 2>/dev/null | head -1))"

# --- 1. Fetch ECC rules ------------------------------------------------------
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

echo "1. Cloning official ECC repository..."
git clone -q --depth 1 "$ECC_REPO" "$TMP_DIR/ECC"

if [ ! -d "$TMP_DIR/ECC/rules/$ECC_LANG" ]; then
  echo "Unknown language pack: $ECC_LANG" >&2
  echo "Available: $(ls "$TMP_DIR/ECC/rules" | grep -v -e common -e README | tr '\n' ' ')" >&2
  exit 1
fi

# --- 2. Install the plugin (with its options set explicitly) -----------------
echo "2. Installing Claude Code plugin $PLUGIN_ID (project scope)..."
claude plugin marketplace add "$MARKETPLACE" >/dev/null 2>&1 \
  || claude plugin marketplace update ecc-lite >/dev/null 2>&1 || true
claude plugin install "$PLUGIN_ID" --scope project \
  --config "hooks_enabled=$HOOKS_ENABLED" \
  --config "hook_profile=$HOOK_PROFILE"

# --- 3. Copy rules -----------------------------------------------------------
echo "3. Copying common rules and $ECC_LANG pack to .claude/rules/ecc/ ..."
mkdir -p .claude/rules/ecc
cp -R "$TMP_DIR/ECC/rules/common" "$TMP_DIR/ECC/rules/$ECC_LANG" .claude/rules/ecc/

# --- Done --------------------------------------------------------------------
cat <<EOF

Done! ECC is installed with $ECC_LANG rules.

Plugin options (saved in ~/.claude/settings.json under pluginConfigs."$PLUGIN_ID"):
  hooks_enabled = $HOOKS_ENABLED   run ECC's lifecycle, quality and safety hooks
  hook_profile  = $HOOK_PROFILE   minimal | standard | strict
To change them, re-run with e.g. ECC_HOOK_PROFILE=strict, or run:
  claude plugin configure $PLUGIN_ID

Load the plugin:
  Terminal:       restart 'claude', or run /reload-plugins in an open session
  VS Code:        Cmd/Ctrl+Shift+P -> "Developer: Reload Window"
  Desktop app:    start a new session
EOF

case "$(basename "${SHELL:-bash}")" in
  zsh)  PROFILE="$HOME/.zshrc" ;;
  bash) PROFILE="$HOME/.bash_profile" ;;
  *)    PROFILE="your shell profile" ;;
esac
if [ "$PATH_FIXED" = "1" ] && ! grep -qs '\.local/bin' "$PROFILE"; then
  cat <<EOF

Note: '$LOCAL_BIN' isn't on your PATH in new terminals yet, so 'claude' won't be found there.
Add it once with:
  echo 'export PATH="\$HOME/.local/bin:\$PATH"' >> $PROFILE && source $PROFILE
EOF
fi
