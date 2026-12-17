# AGENT-HELP: canonical agent help registry

This file is the single source of truth for what each AI agent owns and can be asked to do for {{OWNER_NAME}}. Per-agent `HELP.md` files are thin pointers only. Update this registry first, then the affected `HELP.md` pointer in the same pass.

When {{OWNER_NAME}} says `help` to any agent, that agent reads this file and replies with its own section in full, plus one line each for the other agents.

## Gemini / Antigravity

What it is: Google Gemini app and Antigravity coding agent.

Owns:
- Coding, pull requests, and technical research.
- Scheduled automations configured in `~/.gemini/config/sidecars/`.

Does not own:
- Actions that leave this computer without explicit approval.

Commands:
- `help`: this section plus one line each for other agents.
- `status`: running agents and enabled or paused automations.

Schedules owned: none yet (add schedules here when enabled).

Writes in vault: `AI/gemini/` only, plus daily note Activity log and `Professional/Study/` append-only exception.

## Claude

What it is: Anthropic Claude desktop and Claude Code.

Owns:
- Coding, writing, and analysis when active.

Does not own:
- Actions that leave this computer without explicit approval.

Commands:
- `help`: this section plus one line each for other agents.

Schedules owned: none yet.

Writes in vault: `AI/claude/` only, plus daily note Activity log and `Professional/Study/` append-only exception.

## No drift rule

1. Scope, schedule, or command change: update this registry in the same pass.
2. Update the affected `HELP.md` pointer in the same pass.
3. Update folder `INDEX.md` files and log in today's daily note Activity.
4. Run `python3 AI/Machine/vault_check.py` if shell access is available.
