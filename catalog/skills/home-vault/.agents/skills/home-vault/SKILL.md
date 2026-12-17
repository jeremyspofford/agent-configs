---
name: home-vault
description: Use when working in the home directory (~) on dotfiles, agent-configs, shell config, PowerShell config, git identity, or the Obsidian vault.
---

# Home Directory: Dotfiles, Agent Configs, and Obsidian Vault Context

Working in `~/` covers personal system configuration, plain dotfiles, AI agent configs, and Obsidian vault organization.

## Directory Map

| Path | Purpose |
|---|---|
| `~/workspace/` | Code repositories |
| `~/workspace/dotfiles/` | Public shell, PowerShell, git, starship, nvim, tmux, and herdr packages (`packages/<topic>/`, plain files, no manager lock-in) |
| `~/workspace/agent-configs/` | Public AI-agent-agnostic core (`packages/`), selectable `catalog/{skills,sidecars,rules,mcps}/`, and Obsidian vault starter |
| `~/workspace/agent-configs-private/` | Optional private overlay for personal/host-specific sidecars (`catalog/sidecars/`, `templates/sidecars/`) |
| `~/Obsidian_Vault/` | Obsidian notes (read `~/Obsidian_Vault/AGENTS.md` first) |

## Packages and Selectable Catalog

### From `~/workspace/dotfiles/packages/`

| Package | Platforms | Manages |
|---|---|---|
| `shell` | macOS, Linux, WSL | `.zshrc`, `.zshenv`, `.zprofile`, `.bashrc`, `.bash_profile`, `.commonrc`, `.aliases`, `.config/dotfiles/` |
| `powershell` | Native Windows | `Documents/PowerShell/Microsoft.PowerShell_profile.ps1` and Windows PowerShell 5.1 loader |
| `git` | All | `.config/git/config`, `.config/git/ignore` |
| `starship` | All | `.config/starship.toml` |
| `nvim` | All (opt-in) | `.config/nvim/init.lua` |
| `tmux` | macOS, Linux, WSL (opt-in) | `.tmux.conf` |
| `herdr` | macOS, Linux, WSL (opt-in) | `.config/herdr/config.toml` |

### From `~/workspace/agent-configs/`

| Location | Package / Item | Manages |
|---|---|---|
| `packages/` | `agents` | Canonical `~/.agents/AGENTS.md` |
| `packages/` | `agents-gemini` | Thin `~/.gemini/GEMINI.md` pointer |
| `packages/` | `agents-claude` | Thin `~/.claude/CLAUDE.md` pointer |
| `catalog/skills/` | `eli5`, `home-vault`, `interview-prep`, `my-writing-style`, `tailor-resume` | Individual selectable `~/.agents/skills/<name>/SKILL.md` packages |
| `catalog/sidecars/` | `monthly-subscription-check` | Individual selectable `~/.gemini/config/sidecars/<name>/sidecar.json` packages (personal sidecars live in `~/workspace/agent-configs-private/`) |

Edit source files in the repos and apply using the machine's chosen manager (GNU Stow with `--no-folding`, `rsync -aO` / `robocopy`, or `chezmoi import`). Never put secrets, tokens, hardcoded home-directory paths, or employer/client names into either public repo.

## Machine-Local Files (Never Managed by Dotfiles or Agent Configs)

- `~/.gitconfig` (Git identity and credential helpers; overrides `~/.config/git/config`)
- `~/.ssh/*` and `~/.secrets`
- `~/.zshrc.local`, `~/.bashrc.local`, `~/.commonrc.local`, `~/.aliases.local`, `~/.config/dotfiles/domain`
- `~/Documents/PowerShell/Microsoft.PowerShell_profile.local.ps1`
- `~/.gemini/config/config.json`, `~/.gemini/config/mcp_config.json`, `~/.gemini/settings.json`, `~/.gemini/antigravity/`
- `~/.claude/settings.json`, `~/.claude/.credentials.json`, and all agent caches, sessions, and logs

## Obsidian Vault

Always read `~/Obsidian_Vault/AGENTS.md` first, then your agent's `START-HERE.md`. Respect one writer per AI folder (with the `Professional/Study/` append-only exception), update `INDEX.md` and linking notes in the same pass, and run `AI/Machine/vault_check.py` after any vault write when shell access is available.
