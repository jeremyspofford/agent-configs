---
name: agent-configs-setup
description: Interactive onboarding and customization guide for jeremyspofford/agent-configs. Use when a user asks to set up, onboard, customize, or apply AI agent configs, personal skills, portable sidecars, or the Obsidian vault structure from this repository.
---

# Agent Configs Interactive Setup

Guide the user through setting up and customizing this repository on their machine. Ask one focused step at a time, preview every write before touching `$HOME`, never commit secrets or personal credentials, and never overwrite existing files silently.

## Step 1: Gather preferences (ask interactively)

Ask the user (combining into short multiple-choice or plain questions):

1. **Name and customization mode**:
   - What name should appear in their personal rules or vault files?
   - Are they applying directly from a clone of `agent-configs`, or customizing their own fork?
2. **Operating system and dotfiles manager**:
   - Detect OS (`macOS`, `Linux`, `WSL`, or `Windows`).
   - Ask which manager they want:
     - `GNU Stow` (`stow --no-folding`, macOS/Linux/WSL)
     - `Plain copy` (`rsync -aO` on POSIX, `robocopy` on Windows; zero extra tools)
     - `chezmoi` (`tar` + `chezmoi import`)
     - `Fleet` (if installed on the machine)
3. **AI agents in use**:
   - Always include `packages/agents` (`~/.agents/AGENTS.md` and `~/.agents/skills/`).
   - Ask which adapters to include:
     - `packages/agents-gemini` (Gemini app / Antigravity `~/.gemini/GEMINI.md`)
     - `packages/agents-gemini-sidecars` (opt-in portable Antigravity cron sidecars; start disabled until enabled in Dashboard)
     - `packages/agents-claude` (Claude Code `~/.claude/CLAUDE.md`)
     - Other agent (Codex, Cursor, OpenCode, etc.): offer to create a thin adapter pointer referencing `~/.agents/AGENTS.md`.
4. **Personal skills selection**:
   - List available skills in `packages/agents/.agents/skills/` and confirm whether to keep all or skip any.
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

## Step 3: Backup, preview, and apply packages

1. Check whether target files already exist (`~/.agents/AGENTS.md`, `~/.gemini/GEMINI.md`, `~/.claude/CLAUDE.md`). If any exist as regular files, offer to back them up (for example with a `.bak-YYYY-MM-DD` suffix) before applying.
2. Never overwrite or manage machine-local files: `~/.gemini/config/config.json`, `~/.gemini/config/mcp_config.json`, `~/.gemini/settings.json`, `~/.claude/settings.json`, `~/.claude/.credentials.json`.
3. Preview first (dry run) for the chosen manager:
   - **GNU Stow**: `stow --no-folding -n -v -d <repo>/packages -t "$HOME" <pkgs...>`
   - **Plain copy (POSIX)**: `for pkg in <pkgs>; do rsync -aiO --dry-run <repo>/packages/"$pkg"/ "$HOME"/; done`
   - **Plain copy (Windows)**: `foreach ($pkg in $Pkgs) { robocopy "<repo>\packages\$pkg" "$HOME" /E /L /NJH /NJS }`
   - **chezmoi**: `COPYFILE_DISABLE=1 tar` + `chezmoi import --destination "$HOME"` + `chezmoi diff`
4. Ask for confirmation on the preview, then run the apply command.
5. If the user customized their own fork (for example replacing owner name or vault path in `packages/agents/.agents/AGENTS.md`), show `git diff` and remind them to commit only sanitized changes (never secrets).

## Step 4: Verify and report

1. Verify installed files exist and unmanaged runtime configs (`config.json`, `mcp_config.json`, `settings.json`) are untouched.
2. Remind the user of machine-local follow-ups:
   - Install desired Antigravity Marketplace plugins (not stored in this repo).
   - Enable only host-appropriate sidecars in the Antigravity Automations Dashboard (new sidecars start disabled).
   - Keep local MCP API keys in machine-local `~/.gemini/config/mcp_config.json` (see `docs/examples/mcp_config.example.json`).
3. Mention optional companion repos in the suite:
   - Shell, PowerShell, Git, and Starship dotfiles: `jeremyspofford/dotfiles` (has its own `.agents/skills/dotfiles-setup/SKILL.md`).
   - Fleet (future Layer 1 orchestrator) can manage both repos plus optional private overlays together.
