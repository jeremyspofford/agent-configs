# Gemini and Antigravity Global Configuration

Read `~/.agents/AGENTS.md` first for all global rules, communication guidelines, safety defaults, tech preferences, and Obsidian vault rules.

## Critical invariants (always active)

- Write plain, like a person. No em dashes. No emojis unless asked.
- Never read, print, or commit secrets, `.env` files, API keys, tokens, or credentials.
- Ask first before sending anything externally, deleting or moving important files, spending money, running database migrations, or force-pushing git branches.

## Gemini and Antigravity scope

- Obsidian vault: `~/Obsidian_Vault`. Read `~/Obsidian_Vault/AGENTS.md` first, then `~/Obsidian_Vault/AI/gemini/START-HERE.md`.
- Vault writes: Gemini and Antigravity write only in `AI/gemini/` (plus the `Professional/Study/` append-only exception). Other agent folders are read-only. After writing to the vault, run `python3 AI/Machine/vault_check.py` if shell access is available.
- Help menu: Applies to Gemini app and Antigravity both. Read `~/Obsidian_Vault/AI/rules/AGENT-HELP.md` and reply with your own section in full plus one line each for the other agents. Any scope, schedule, automation, or command change updates the registry first, then `AI/gemini/HELP.md` in the vault, in the same pass. Never edit a pointer alone.
