# ECC-Lite

A lightweight way to use **[ECC (formerly Everything Claude Code)](https://github.com/affaan-m/ECC)** in a project without bloating your AI's context window.

This repo is a Claude Code **plugin marketplace** that serves the official ECC plugin, pinned to a reviewed commit, plus setup scripts that copy only the shared common rules and a single language pack into your project's `.claude/rules/ecc/` folder (instead of all 280+ skills' worth of rules).

## Prerequisites

* **Git** installed and available in your terminal.
* **Claude Code CLI** (`claude`). The setup scripts (Option 2) install it for you with the official installer if it's missing. To opt out, set `ECC_NO_AUTO_INSTALL=1` (or pass `-NoAutoInstall` on Windows). The Claude desktop app and the VS Code extension don't put a `claude` command in your terminal, so you still need the CLI for these commands.

## Option 1: Install the plugin from this marketplace

Inside Claude Code:

```text
/plugin marketplace add dewaynea/ECC-Lite
/plugin install ecc@ecc-lite
```

Or from your shell (`--scope project` enables it for this repo only):

```bash
claude plugin marketplace add dewaynea/ECC-Lite
claude plugin install ecc@ecc-lite --scope project
```

> Claude Code plugins can't ship rules, so this installs ECC's agents, skills, commands and hooks only. Use Option 2 to also get the rules.

## Option 2: One command (plugin + rules)

Run from your **project's root directory**. Replace `typescript` with your language (`python`, `golang`, `rust`, `java`, `react`, …).

### macOS / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/dewaynea/ECC-Lite/main/setup-ecc.sh | bash -s typescript
```

### Windows (PowerShell)

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/dewaynea/ECC-Lite/main/setup-ecc.ps1))) -Lang typescript
```

Or download `setup-ecc.sh` / `setup-ecc.ps1` and run `./setup-ecc.sh python` or `.\setup-ecc.ps1 -Lang python`.

The script:
1. Finds `claude`, adding `~/.local/bin` to `PATH` for the rest of the run if that's where it is, or installs Claude Code if it's missing.
2. Installs `ecc@ecc-lite` at project scope, with both plugin options set explicitly, so no "options not yet set" warning appears.
3. Copies `common` plus your language pack into `.claude/rules/ecc/`.

If Claude Code had to be installed or found in `~/.local/bin`, the script prints the one line to add to your shell profile so `claude` also works in new terminals.

## Load the plugin after installing

| Where you use Claude Code | What to do |
| :- | :- |
| Terminal (`claude`) | Restart `claude`, or run `/reload-plugins` in an open session |
| VS Code extension | Command Palette (`Cmd/Ctrl+Shift+P`) → **Developer: Reload Window** |
| Desktop app | Start a new session |

## Configuration

The ECC plugin has two options. Both have defaults, and the setup scripts write them explicitly:

| Option | Values | Default | What it does |
| :- | :- | :- | :- |
| `hooks_enabled` | `true` / `false` | `true` | Runs ECC's local lifecycle, quality and safety hooks. Set to `false` to keep skills and commands without hook automation |
| `hook_profile` | `minimal` / `standard` / `strict` | `standard` | How much hook automation runs. Invalid values fall back to `standard` |

**Set them at install time** with environment variables (macOS / Linux) or parameters (Windows):

```bash
curl -fsSL https://raw.githubusercontent.com/dewaynea/ECC-Lite/main/setup-ecc.sh | ECC_HOOK_PROFILE=strict bash -s typescript
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/dewaynea/ECC-Lite/main/setup-ecc.ps1))) -Lang typescript -HookProfile strict
```

Re-running the script with new values updates them.

**Change them later** from any terminal. This also works if you only use the VS Code extension:

```bash
claude plugin configure ecc@ecc-lite                       # show the current options
echo '{"hook_profile":"strict"}' | claude plugin configure ecc@ecc-lite --values-stdin
```

Inside a Claude Code terminal session, `/plugin configure ecc@ecc-lite` does the same.

**Where they're stored:** `~/.claude/settings.json`, under the installed plugin's ID, which is `ecc@ecc-lite` for this marketplace:

```json
{
  "pluginConfigs": {
    "ecc@ecc-lite": {
      "options": {
        "hooks_enabled": true,
        "hook_profile": "standard"
      }
    }
  }
}
```

> **Plugin ID:** the key must match the ID you installed: `ecc@ecc-lite` from this marketplace, or `ecc@ecc` from the official `affaan-m/ECC` one. A `pluginConfigs."ecc@ecc"` entry has no effect on an `ecc@ecc-lite` install. To override the options for a single session, without editing settings, ECC also reads the environment variables `ECC_HOOK_PROFILE` and `ECC_HOOKS_ENABLED`. These take priority over the saved options.

## Updating the pinned ECC version

`.claude-plugin/marketplace.json` pins ECC to a specific commit `sha`, so users only get versions you have reviewed. To move to a newer ECC release, review the upstream changes, then update the `sha` to the new full 40-character commit hash and push. Users then run `/plugin marketplace update ecc-lite`.

## Important notes

* **Security:** The marketplace points only at the official `affaan-m/ECC` repository. Fake mirrors may contain malicious code.
* **Avoid stacking:** Don't combine this with ECC's full manual install (`install.sh --profile full`) or the upstream `ecc@ecc` plugin; duplicate configurations waste context tokens.
* **Teammates:** with `--scope project`, the plugin is enabled in `.claude/settings.json`. Each teammate still runs `claude plugin install ecc@ecc-lite --scope project` once.
* **Git ignore (optional):** to keep the rules out of your shared repo, add `.claude/rules/ecc/` to `.gitignore`.

## Uninstall

Run from your project root.

**1. Remove the plugin.** Use the scope you installed with (`--scope project` if you used the setup scripts; leave it off for a default user-scope install):

```bash
claude plugin uninstall ecc@ecc-lite --scope project
```

Inside Claude Code you can instead run `/plugin`, open the **Installed** tab, select `ecc` and choose **Uninstall**.

**2. Remove the rules** copied by the setup script:

```bash
rm -rf .claude/rules/ecc          # macOS / Linux
```

```powershell
Remove-Item -Recurse -Force .claude\rules\ecc   # Windows
```

**3. (Optional) Remove the marketplace** if no other project uses it. This also uninstalls every plugin installed from it, on every scope:

```bash
claude plugin marketplace remove ecc-lite
```

If you committed `.claude/settings.json` or `.claude/rules/ecc/`, commit the change so teammates get it too. Restart `claude` (or run `/reload-plugins`) afterwards.

## Migrate to full ECC

ECC-Lite is the official ECC plugin pinned to a reviewed commit, plus one rule pack. Moving to full ECC means dropping the pin and/or adding more of ECC. Pick **one** path — ECC warns against stacking the plugin with a full manual install, because duplicates waste context.

**First, remove ECC-Lite's plugin** (keep `.claude/rules/ecc/` if you're going with Path A):

```bash
claude plugin uninstall ecc@ecc-lite --scope project
```

### Path A — Official plugin, latest version (recommended)

Same plugin, tracking upstream instead of a pinned commit:

```bash
claude plugin marketplace add affaan-m/ECC
claude plugin install ecc@ecc --scope project
```

Add more rule packs whenever you need them (each one is always-loaded context, so only add stacks you use):

```bash
git clone --depth 1 https://github.com/affaan-m/ECC /tmp/ECC
cp -R /tmp/ECC/rules/python /tmp/ECC/rules/react .claude/rules/ecc/   # your stacks
rm -rf /tmp/ECC
```

Third-party marketplaces don't auto-update by default. To update later, run `claude plugin update ecc@ecc`, or enable auto-update for `ecc` in `/plugin` → **Marketplaces**.

### Path B — Full manual install (no plugin)

ECC's own installer with every module and the hook runtime. Run from your **project root**. Remove ECC-Lite's rules first — the installer skips files it didn't create, so it won't manage them otherwise:

```bash
rm -rf .claude/rules/ecc
git clone https://github.com/affaan-m/ECC.git ~/ECC
bash ~/ECC/install.sh --target claude-project --profile full --enable-hooks   # this project only
# or, for every project on this machine:
# bash ~/ECC/install.sh --profile full --enable-hooks
```

Add `--dry-run` first to preview what will be written. On Windows use `~\ECC\install.ps1` with the same flags. Replace `--enable-hooks` with `--no-hooks` to skip the hook runtime. Keep the `~/ECC` checkout: to undo the install later, run `node ~/ECC/scripts/ecc.js uninstall --dry-run`, then without `--dry-run`, from the same project root. See ECC's README for profiles (`minimal`, `core`, `full`).

### Going back to ECC-Lite

Uninstall whichever full setup you used (`claude plugin uninstall ecc@ecc --scope project` for Path A, ECC's uninstall command for Path B), then run the ECC-Lite install again.

## Credits & sources

* **ECC framework & repository:** created and maintained by **Affaan Mustafa** (`affaan-m`) under the MIT License.
  * GitHub: [github.com/affaan-m/ECC](https://github.com/affaan-m/ECC)
  * Official site: [ecc.tools](https://ecc.tools)
  * Creator website: [affaanmustafa.com](https://affaanmustafa.com)
* **Low-footprint methodology:** adapted from the walkthrough *"ECC Hit 235,000 Stars in 6 Months — I Installed It to See Why"* by **Hyperautomation Labs** (YouTube).
