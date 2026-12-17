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
   - List each available skill directory under `catalog/skills/` and let the user pick only the ones they want (for example `eli5`, `interview-prep`, `my-writing-style`, `tailor-resume`).
   - If they use Antigravity, read `catalog/sidecars/README.md` and list available sidecars with their scope (`generic` vs `personal example`). Remind them to customize repo/brand names and timezone on any personal-example sidecar in their fork or local copy before enabling it in the Automations Dashboard.
   - Read `catalog/rules/README.md` (for example `git-safety`, `plain-writing`, `security-hygiene`) and `catalog/mcps/README.md` (for example `context7`, `playwright`, `fetch`) and ask which optional rules or secret-free MCP reference templates they want.
5. **Obsidian integration**:
   - Ask: "Do you use Obsidian?"
     - **No**: note that Obsidian vault rules in `~/.agents/AGENTS.md` (and adapters) can be trimmed in their local copy or fork, and skip Step 2.
     - **Yes, integrate an existing vault**: ask for the vault path (default `~/Obsidian_Vault`).
     - **Yes, create a new vault with this structure**: ask for the target path (default `~/Obsidian_Vault`).
   - If the user picks a vault path other than `~/Obsidian_Vault`, note that `~/Obsidian_Vault` in `packages/agents/.agents/AGENTS.md` and the adapter files should be updated to their chosen path (in their fork or a local copy).

## Step 2: Obsidian vault setup (only if chosen)

### Option A: Integrate an existing vault (non-destructive)
1. Inspect the user's vault path read-only. Never delete, move, or rewrite existing notes.
2. Check which starter pieces from `templates/obsidian-vault/` are missing:
   - Root `AGENTS.md`, plus thin pointers (`GEMINI.md`, `CLAUDE.md`) only for agents chosen in Step 1
   - `AI/` core files and folders: `AI/INDEX.md`, `AI/SPACES.md`, `AI/shared/`, `AI/rules/AGENT-HELP.md`, `AI/skills/`, `AI/Machine/vault_check.py`, and only the per-agent folders chosen in Step 1 (`AI/gemini/`, `AI/claude/`)
   - Optional `Professional/INDEX.md` and `Professional/Study/`
   - Optional daily note template `Personal/Templates/Daily.md` (if they already have a daily template, update the `[[Personal/Templates/Daily]]` link in `AGENTS.md` to point at their existing template instead)
3. Show the exact list of new files/folders to add and ask for confirmation before writing.
4. Copy only missing files, replace `{{OWNER_NAME}}` with the user's name in `AGENTS.md`, `AI/SPACES.md`, and `AI/rules/AGENT-HELP.md`, and prune links and sections for any unused agent from `AGENTS.md`, `AI/INDEX.md`, and `AI/rules/AGENT-HELP.md`.
5. If an existing root `INDEX.md` is present, offer to append links to the newly added top-level items (`AGENTS`, chosen agent pointers, `AI/INDEX`, `Professional/INDEX`) rather than overwriting it.
6. If the vault uses an `INDEX.md` layout, offer to run `python3 <vault>/AI/Machine/vault_check.py <vault>` and report results plainly; if the existing vault does not use `INDEX.md` in every folder, explain what `vault_check.py` checks before running it.

### Option B: Create a new vault from `templates/obsidian-vault/`
1. Verify the target directory does not already contain a vault (if it exists and is non-empty, stop and ask).
2. Copy `templates/obsidian-vault/` to the target path.
3. Replace `{{OWNER_NAME}}` with the user's name in `AGENTS.md`, `AI/SPACES.md`, and `AI/rules/AGENT-HELP.md`.
4. Keep only the agent folders matching Step 1. For each unused agent (for example `claude`), remove its folder (`AI/claude/`), root pointer (`CLAUDE.md`), links in `INDEX.md` and `AI/INDEX.md`, prose/table references in `AGENTS.md`, and its section in `AI/rules/AGENT-HELP.md`.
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
     stow --no-folding -n -v -d <repo>/catalog/rules -t "$HOME" <chosen-rules...>
     stow --no-folding -n -v -d <repo>/catalog/sidecars -t "$HOME" <chosen-sidecars...>
     ```
   - **Plain copy (POSIX)**: `rsync -aiO --dry-run` each chosen directory under `packages/`, `catalog/skills/`, `catalog/rules/`, and `catalog/sidecars/` into `"$HOME"/`.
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
