# agent-configs

Plain, AI-agent-agnostic configuration packages and an optional Obsidian vault starter
template. Zero manager logic, zero templates, no manager lock-in. Works on macOS, Linux,
WSL, and native Windows with GNU Stow, plain copy (`rsync` / `robocopy`), or chezmoi.

Part of a modular 3-repo suite:
- [jeremyspofford/dotfiles](https://github.com/jeremyspofford/dotfiles): shell, PowerShell, Git, and Starship dotfiles
- **jeremyspofford/agent-configs** (this repo): canonical AI agent rules, personal skills, thin per-agent adapters, portable sidecars, and Obsidian vault starter
- `fleet` (future Layer 1 orchestrator): manages any combination of `dotfiles`, `agent-configs`, and private overlays across machines

## Interactive setup with an AI agent

This repository includes an onboarding skill at
[.agents/skills/agent-configs-setup/SKILL.md](.agents/skills/agent-configs-setup/SKILL.md).
Clone the repo and give any AI coding agent this prompt:

```text
Read .agents/skills/agent-configs-setup/SKILL.md in this repo and walk me through setting up and customizing my AI agent configs (and Obsidian vault if I want one).
```

The skill asks your name, OS, preferred manager, which AI agents you use, and whether you
want to skip Obsidian, integrate an existing vault, or scaffold a new vault from
`templates/obsidian-vault/`.

## Packages

| Package | Contents |
|---|---|
| `packages/agents` | Canonical `~/.agents/AGENTS.md` and portable personal `~/.agents/skills/` |
| `packages/agents-gemini` | Thin `~/.gemini/GEMINI.md` pointer to `~/.agents/AGENTS.md` |
| `packages/agents-gemini-sidecars` | Portable, cross-platform Antigravity cron sidecars (`~/.gemini/config/sidecars/`) |
| `packages/agents-claude` | Thin `~/.claude/CLAUDE.md` pointer to `~/.agents/AGENTS.md` |

## Manual install (macOS and Linux/WSL)

```bash
mkdir -p ~/workspace
git clone git@github.com:jeremyspofford/agent-configs.git ~/workspace/agent-configs
PKGS="agents agents-gemini"
# Optional additions: agents-gemini-sidecars agents-claude
```

### GNU Stow (always use `--no-folding`)

```bash
stow --no-folding -n -v -d ~/workspace/agent-configs/packages -t "$HOME" $PKGS   # preview
stow --no-folding -v -d ~/workspace/agent-configs/packages -t "$HOME" $PKGS      # apply
```

### Plain copy (`rsync`, no manager installed)

```bash
for pkg in $PKGS; do rsync -aiO --dry-run ~/workspace/agent-configs/packages/"$pkg"/ "$HOME"/; done
for pkg in $PKGS; do rsync -aiO ~/workspace/agent-configs/packages/"$pkg"/ "$HOME"/; done
```

### chezmoi

```bash
chezmoi init
tmp=$(mktemp -d)
for pkg in $PKGS; do
  COPYFILE_DISABLE=1 tar -C ~/workspace/agent-configs/packages/"$pkg" -cf "$tmp/$pkg.tar" .
  chezmoi import --destination "$HOME" "$tmp/$pkg.tar"
done
rm -rf "$tmp"
chezmoi diff
chezmoi apply
```

## Manual install (native Windows PowerShell)

```powershell
New-Item -ItemType Directory -Force "$HOME\workspace" | Out-Null
git clone git@github.com:jeremyspofford/agent-configs.git "$HOME\workspace\agent-configs"
$Pkgs = @("agents", "agents-gemini")
foreach ($pkg in $Pkgs) { robocopy "$HOME\workspace\agent-configs\packages\$pkg" "$HOME" /E /NJH /NJS }
```

## Obsidian vault starter (`templates/obsidian-vault/`)

`templates/obsidian-vault/` holds a clean, plain-Markdown vault structure (`AGENTS.md`,
`Personal/`, `AI/`, `AI/rules/AGENT-HELP.md`, `Professional/Study/`, `INDEX.md` files, and
`AI/Machine/vault_check.py`). Validate any vault against its index and link rules with:

```bash
python3 templates/obsidian-vault/AI/Machine/vault_check.py ~/Obsidian_Vault
```

## Machine-local files (never managed here)

- `~/.gemini/config/config.json`, `~/.gemini/config/mcp_config.json`, `~/.gemini/settings.json` (see [docs/examples/mcp_config.example.json](docs/examples/mcp_config.example.json))
- `~/.gemini/antigravity/` (runtime state, caches, logs, sessions, Marketplace plugins)
- `~/.claude/settings.json`, `~/.claude/.credentials.json`, and all Claude sessions/caches

## Tests

- Unit, hygiene, and vault template checks: `python3 -m unittest discover -s tests -v`
- POSIX apply tests (throwaway homes): `bash tests/apply.sh`
- Windows apply tests (throwaway homes): `pwsh -NoProfile -File tests/apply.ps1`
