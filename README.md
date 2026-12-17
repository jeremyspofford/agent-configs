# agent-configs

Plain, AI-agent-agnostic core configuration packages, a pick-and-choose catalog of
individual skills and sidecars, and an optional Obsidian vault starter template. Zero
manager logic, zero templates, no manager lock-in. Works on macOS, Linux, WSL, and native
Windows with GNU Stow, plain copy (`rsync` / `robocopy`), or chezmoi.

Part of a modular 3-repo suite:
- [jeremyspofford/dotfiles](https://github.com/jeremyspofford/dotfiles): shell, PowerShell, Git, and Starship dotfiles
- **jeremyspofford/agent-configs** (this repo): canonical AI agent rules, selectable catalog of skills/sidecars/rules/MCP templates, thin per-agent adapters, and Obsidian vault starter
- `fleet` (future Layer 1 orchestrator): manages any combination of `dotfiles`, `agent-configs`, and private overlays across machines

## Interactive setup with an AI agent

This repository includes an onboarding skill at
[.agents/skills/agent-configs-setup/SKILL.md](.agents/skills/agent-configs-setup/SKILL.md).
Clone the repo and give any AI coding agent this prompt:

```text
Read .agents/skills/agent-configs-setup/SKILL.md in this repo and walk me through setting up and customizing my AI agent configs (and Obsidian vault if I want one).
```

The skill asks your name, OS, preferred manager, which AI agents you use, which individual
skills and sidecars to install from `catalog/`, and whether you want to skip Obsidian,
integrate an existing vault, or scaffold a new vault from `templates/obsidian-vault/`.

## Core packages (`packages/`)

| Package | Contents |
|---|---|
| `packages/agents` | Canonical `~/.agents/AGENTS.md` |
| `packages/agents-gemini` | Thin `~/.gemini/GEMINI.md` pointer to `~/.agents/AGENTS.md` |
| `packages/agents-claude` | Thin `~/.claude/CLAUDE.md` pointer to `~/.agents/AGENTS.md` |

## Selectable catalog (`catalog/`)

Every item under `catalog/<kind>/<name>/` is a self-contained, plain home-relative package,
so you can pick any subset with Stow, `rsync`, `robocopy`, `chezmoi`, or Fleet.

| Kind | Available items | Target path |
|---|---|---|
| `catalog/skills/` | `eli5`, `interview-prep`, `my-writing-style`, `tailor-resume` | `~/.agents/skills/<name>/SKILL.md` |
| `catalog/rules/` | `git-safety`, `plain-writing`, `security-hygiene` (see [catalog/rules/README.md](catalog/rules/README.md)) | `~/.agents/rules/<name>.md` |
| `catalog/sidecars/` | `monthly-subscription-check` | `~/.gemini/config/sidecars/<name>/sidecar.json` |
| `catalog/mcps/` | `context7`, `playwright`, `fetch` (see [catalog/mcps/README.md](catalog/mcps/README.md)) | Reference snippets only (never overwrite local keys) |

## Manual install (macOS and Linux/WSL)

```bash
mkdir -p ~/workspace
git clone git@github.com:jeremyspofford/agent-configs.git ~/workspace/agent-configs

CORE="agents agents-gemini"                        # optional: agents-claude
SKILLS="eli5 my-writing-style"                     # pick any subset from catalog/skills/
RULES="git-safety plain-writing security-hygiene"  # optional: pick any subset from catalog/rules/
SIDECARS="monthly-subscription-check"              # pick any subset from catalog/sidecars/
```

### GNU Stow (always use `--no-folding`)

```bash
stow --no-folding -v -d ~/workspace/agent-configs/packages -t "$HOME" $CORE
stow --no-folding -v -d ~/workspace/agent-configs/catalog/skills -t "$HOME" $SKILLS
stow --no-folding -v -d ~/workspace/agent-configs/catalog/rules -t "$HOME" $RULES
stow --no-folding -v -d ~/workspace/agent-configs/catalog/sidecars -t "$HOME" $SIDECARS
```

Add `-n` to preview any command without writing files.

### Plain copy (`rsync`, no manager installed)

```bash
for p in $CORE; do rsync -aiO ~/workspace/agent-configs/packages/"$p"/ "$HOME"/; done
for s in $SKILLS; do rsync -aiO ~/workspace/agent-configs/catalog/skills/"$s"/ "$HOME"/; done
for r in $RULES; do rsync -aiO ~/workspace/agent-configs/catalog/rules/"$r"/ "$HOME"/; done
for c in $SIDECARS; do rsync -aiO ~/workspace/agent-configs/catalog/sidecars/"$c"/ "$HOME"/; done
```

### chezmoi

```bash
chezmoi init
tmp=$(mktemp -d)
for dir in \
  $(for p in $CORE; do echo ~/workspace/agent-configs/packages/"$p"; done) \
  $(for s in $SKILLS; do echo ~/workspace/agent-configs/catalog/skills/"$s"; done) \
  $(for r in $RULES; do echo ~/workspace/agent-configs/catalog/rules/"$r"; done) \
  $(for c in $SIDECARS; do echo ~/workspace/agent-configs/catalog/sidecars/"$c"; done); do
  name=$(basename "$dir")
  COPYFILE_DISABLE=1 tar -C "$dir" -cf "$tmp/$name.tar" .
  chezmoi import --destination "$HOME" "$tmp/$name.tar"
done
rm -rf "$tmp"
chezmoi diff
chezmoi apply
```

## Manual install (native Windows PowerShell)

```powershell
New-Item -ItemType Directory -Force "$HOME\workspace" | Out-Null
git clone git@github.com:jeremyspofford/agent-configs.git "$HOME\workspace\agent-configs"
$Dirs = @(
  "$HOME\workspace\agent-configs\packages\agents",
  "$HOME\workspace\agent-configs\packages\agents-gemini",
  "$HOME\workspace\agent-configs\catalog\skills\eli5",
  "$HOME\workspace\agent-configs\catalog\skills\my-writing-style"
)
foreach ($d in $Dirs) { robocopy $d "$HOME" /E /NJH /NJS }
```

## Daily update across repos (one-liner)

On macOS, Linux, or WSL (GNU Stow):

```bash
for r in dotfiles agent-configs agent-configs-private; do if [ -d "$HOME/workspace/$r/.git" ]; then git -C "$HOME/workspace/$r" pull --ff-only || exit 1; fi; done && stow --no-folding --restow -d ~/workspace/dotfiles/packages -t "$HOME" shell git starship && stow --no-folding --restow -d ~/workspace/agent-configs/packages -t "$HOME" agents agents-gemini agents-claude && if [ -f ~/workspace/agent-configs-private/scripts/apply-templates.py ]; then python3 ~/workspace/agent-configs-private/scripts/apply-templates.py; fi
```

Include any optional `dotfiles` packages (`nvim`, `tmux`, `herdr`) and chosen `catalog/skills/` or `catalog/sidecars/` names in the `stow --restow` calls above if you manage them on that machine.

On native Windows PowerShell:

```powershell
foreach ($r in @("dotfiles", "agent-configs", "agent-configs-private")) { $p = "$HOME\workspace\$r"; if (Test-Path "$p\.git") { git -C $p pull --ff-only } }; if (Test-Path "$HOME\workspace\agent-configs-private\scripts\apply-templates.py") { python "$HOME\workspace\agent-configs-private\scripts\apply-templates.py" }
```

## Uninstall / remove a package or catalog item

- **GNU Stow:**
  ```bash
  stow -D -v -d ~/workspace/agent-configs/catalog/skills -t "$HOME" eli5
  stow -D -v -d ~/workspace/agent-configs/catalog/rules -t "$HOME" git-safety
  stow -D -v -d ~/workspace/agent-configs/catalog/sidecars -t "$HOME" monthly-subscription-check
  stow -D -v -d ~/workspace/agent-configs/packages -t "$HOME" agents-claude
  ```
- **Plain copy (`rsync` / `robocopy`):** delete the copied target directory or file from `$HOME` manually (copy mode is additive until Fleet tracks hashes).
- **chezmoi:** `chezmoi destroy <target-path>` (or `chezmoi forget <target-path>` to stop managing while keeping the local file).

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
