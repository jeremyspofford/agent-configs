---
name: agent-configs-setup
description: Interactive onboarding and customization guide for jeremyspofford/agent-configs. Use when a user asks to set up, onboard, customize, or selectively install AI agent configs, catalog skills, rules, sidecars, or the Obsidian vault structure from this repository.
---

# Agent Configs Interactive Setup

Guide the user through setting up and customizing this repository on their machine. Ask one focused step at a time, preview every write before touching `$HOME`, never commit secrets or personal credentials, and never overwrite existing files silently.

## Step 1: Gather preferences (ask interactively)

Ask the user:

1. **Name and customization mode**:
   - What name should appear in their personal rules or vault files?
   - Are they applying directly from a clone of `agent-configs`, or customizing their own fork?
2. **Operating system and dotfiles manager**:
   - Detect OS (`macOS`, `Linux`, `WSL`, or `Windows`).
   - Ask which manager they want:
     - `GNU Stow` (`stow --no-folding`, macOS/Linux/WSL)
     - `Plain copy` (`rsync -aO` on POSIX, `robocopy` on Windows; zero extra tools)
     - `chezmoi` (`COPYFILE_DISABLE=1 tar` + `chezmoi import`)
     - `Fleet` (if installed on the machine)
3. **Core agent packages (`packages/`)**:
   - Always include `agents` (`~/.agents/AGENTS.md`).
   - Ask which thin adapters to include:
     - `agents-gemini` (Gemini app / Antigravity `~/.gemini/GEMINI.md`)
     - `agents-claude` (Claude Code `~/.claude/CLAUDE.md`)
     - Other agent (Codex, Cursor, OpenCode, etc.): offer to create a thin adapter pointer referencing `~/.agents/AGENTS.md`.
4. **Selectable catalog items (`catalog/`)**:
   - List each available skill directory under `catalog/skills/` and let the user pick only the ones they want (for example `eli5`, `my-writing-style`, `home-vault`, `tailor-resume`, `interview-prep`).
   - List each available sidecar under `catalog/sidecars/` (if they use Antigravity) and let the user pick only the ones they want (note that new sidecars start disabled until enabled in the Automations Dashboard).
   - Check `catalog/rules/` and `catalog/mcps/` for any optional rule packages or secret-free MCP reference templates.
5. **Obsidian integration**:
   - Ask: "Do you use Obsidian?"
     - **No**: note that Obsidian vault rules in `~/.agents/AGENTS.md` (and adapters) can be trimmed in their local copy or fork, and skip Step 2.
     - **Yes, integrate an existing vault**: ask for the vault path (default `~/Obsidian_Vault`).
     - **Yes, create a new vault with this structure**: ask for the target path (default `~/Obsidian_Vault`).

## Step 2: Obsidian vault setup (only if chosen)

### Option A: Integrate an existing vault (non-destructive)
1. Inspect the user's vault path read-only. Never delete, move, or rewrite existing notes.
2. Check which starter pieces are missing:
   - Root `AGENTS.md` (plus thin `GEMINI.md` / `CLAUDE.md` pointers for their chosen agents)
   - `AI/` folders (`AI/shared/`, `AI/rules/AGENT-HELP.md`, `AI/Machine/vault_check.py`, and one folder per agent they use)
   - `Professional/Study/` (optional shared append-only study folder)
3. Show the exact list of new files/folders to add and ask for confirmation before writing.
4. Copy only missing files from `templates/obsidian-vault/`, replace `{{OWNER_NAME}}` with the user's name, and avoid overwriting any existing note.
5. If the vault already has a different folder layout, explain that `vault_check.py` checks `INDEX.md` coverage in every folder and ask before running or modifying indexes.

### Option B: Create a new vault from `templates/obsidian-vault/`
1. Verify the target directory does not already contain a vault (if it exists and is non-empty, stop and ask).
2. Copy `templates/obsidian-vault/` to the target path.
3. Replace `{{OWNER_NAME}}` with the user's name in `AGENTS.md`, `AI/SPACES.md`, and `AI/rules/AGENT-HELP.md`.
4. Keep only the agent folders matching Step 1 (if removing an unused agent folder like `AI/claude/`, also remove its line from `AI/INDEX.md`, `AGENTS.md`, `INDEX.md`, and `CLAUDE.md`).
5. Run the vault checker and verify exit code 0:
   ```bash
   python3 <vault>/AI/Machine/vault_check.py <vault>
   ```
6. Tell the user to open `<vault>` in Obsidian ("Open folder as vault").

## Step 3: Backup, preview, and apply selected packages and catalog items

1. Check whether any target files already exist as regular files. Offer to back them up (for example in `~/.local/state/agent-configs-backup-YYYY-MM-DD/`) before applying.
2. Never overwrite or manage machine-local files: `~/.gemini/config/config.json`, `~/.gemini/config/mcp_config.json`, `~/.gemini/settings.json`, `~/.claude/settings.json`, `~/.claude/.credentials.json`.
3. Preview first (dry run) for the chosen manager:
   - **GNU Stow**:
     ```bash
     stow --no-folding -n -v -d <repo>/packages -t "$HOME" <core-pkgs...>
     stow --no-folding -n -v -d <repo>/catalog/skills -t "$HOME" <chosen-skills...>
     stow --no-folding -n -v -d <repo>/catalog/sidecars -t "$HOME" <chosen-sidecars...>
     ```
   - **Plain copy (POSIX)**: `rsync -aiO --dry-run` each chosen directory under `packages/`, `catalog/skills/`, and `catalog/sidecars/` into `"$HOME"/`.
   - **Plain copy (Windows)**: `robocopy <dir> "$HOME" /E /L /NJH /NJS` for each chosen directory.
   - **chezmoi**: `chezmoi init`, archive each chosen directory with `COPYFILE_DISABLE=1 tar`, import via `chezmoi import --destination "$HOME"`, then `chezmoi diff`.
4. Ask for confirmation on the preview, then run the apply command.

## Step 4: Verify and report

1. Verify selected files exist, unselected catalog items were NOT installed, and unmanaged runtime configs (`config.json`, `mcp_config.json`, `settings.json`) are untouched.
2. Remind the user of machine-local follow-ups:
   - Install desired Antigravity Marketplace plugins (not stored in this repo).
   - Enable only host-appropriate sidecars in the Antigravity Automations Dashboard.
   - Keep local MCP API keys in machine-local `~/.gemini/config/mcp_config.json` (see `docs/examples/mcp_config.example.json`).
3. Mention optional companion repos in the suite:
   - Shell, PowerShell, Git, and Starship dotfiles: `jeremyspofford/dotfiles` (has `.agents/skills/dotfiles-setup/SKILL.md`).
   - Fleet (future Layer 1 orchestrator) can manage both repos plus optional private overlays together.
