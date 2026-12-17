# Claude Global Configuration

Read `~/.agents/AGENTS.md` first for all global rules, communication guidelines, safety defaults, tech preferences, and Obsidian vault rules.

## Critical invariants (always active)

- Write plain, like a person. No em dashes. No emojis unless asked.
- Never read, print, or commit secrets, `.env` files, API keys, tokens, or credentials.
- Ask first before sending anything externally, deleting or moving important files, spending money, running database migrations, or force-pushing git branches.

## Claude scope

- Obsidian vault: `~/Obsidian_Vault`. Read `~/Obsidian_Vault/AGENTS.md` first, then `~/Obsidian_Vault/AI/Claude/START-HERE.md`.
- Vault writes: Write only in `AI/Claude/` (plus the `Professional/Study/` append-only exception). Other agent folders are read-only. After writing to the vault, run `python3 AI/Machine/vault_check.py` if shell access is available.
- Help menu: Read `~/Obsidian_Vault/AI/rules/AGENT-HELP.md` and reply with the Claude section in full plus one line each for the other agents. Any scope, schedule, automation, or command change updates the registry first, then `~/Obsidian_Vault/AI/Claude/HELP.md` in the same pass. Never edit a pointer alone.
- Status: Claude is retiring (schedules paused, access ends Jan 5, 2027). Do not create new Claude schedules.
