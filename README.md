# ECC-Lite

A lightweight way to use **[ECC (formerly Everything Claude Code)](https://github.com/affaan-m/ECC)** in a project without bloating your AI's context window.

This repo is a Claude Code **plugin marketplace** that serves the official ECC plugin, pinned to a reviewed commit, plus setup scripts that copy only the shared common rules and a single language pack into your project's `.claude/rules/ecc/` folder (instead of all 280+ skills' worth of rules).

## Prerequisites

* **Git** installed and available in your terminal.
* **Claude Code CLI** (`claude`) installed and authenticated.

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

Restart `claude` (or run `/reload-plugins`) afterwards.

## Updating the pinned ECC version

`.claude-plugin/marketplace.json` pins ECC to a specific commit `sha`, so users only get versions you have reviewed. To move to a newer ECC release, review the upstream changes, then update the `sha` to the new full 40-character commit hash and push. Users then run `/plugin marketplace update ecc-lite`.

## Important notes

* **Security:** The marketplace points only at the official `affaan-m/ECC` repository. Fake mirrors may contain malicious code.
* **Avoid stacking:** Don't combine this with ECC's full manual install (`install.sh --profile full`) or the upstream `ecc@ecc` plugin; duplicate configurations waste context tokens.
* **Teammates:** with `--scope project`, the plugin is enabled in `.claude/settings.json`. Each teammate still runs `claude plugin install ecc@ecc-lite --scope project` once.
* **Git ignore (optional):** to keep the rules out of your shared repo, add `.claude/rules/ecc/` to `.gitignore`.

## Credits & sources

* **ECC framework & repository:** created and maintained by **Affaan Mustafa** (`affaan-m`) under the MIT License.
  * GitHub: [github.com/affaan-m/ECC](https://github.com/affaan-m/ECC)
  * Official site: [ecc.tools](https://ecc.tools)
  * Creator website: [affaanmustafa.com](https://affaanmustafa.com)
* **Low-footprint methodology:** adapted from the walkthrough *"ECC Hit 235,000 Stars in 6 Months — I Installed It to See Why"* by **Hyperautomation Labs** (YouTube).
