# AGENTS.md: read this first

This vault is plain Markdown files owned by {{OWNER_NAME}}. Any AI tool can work here as long as it follows these rules.

Start with [[INDEX]] for the map. Metadata files are UPPERCASE: `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `INDEX.md`, `SPACES.md`, `README.md`, `START-HERE.md`. `CLAUDE.md` and `GEMINI.md` are thin pointers back to this file. Do not read the whole vault to get context. Pull only what the job needs.

## The one hard line: Personal vs AI

| Side | What lives there | What you may do |
|---|---|---|
| `Personal/` | Owner's own thinking: daily notes, templates. | Organize, move, link, fill properties. Append to the daily note Activity log. Never write your own ideas, summaries, or opinions here. |
| `AI/` | Agent side. See [[AI/INDEX]]. | Write only in your own folder. One writer per folder, everyone else read-only. |

If unsure which side something belongs on, it goes in `AI/`. The owner can promote it to `Personal/` themselves.

## Map

| Folder | Purpose |
|---|---|
| `Personal/Daily Notes/` | One note per day, `YYYY-MM-DD.md`. Activity is the log. |
| `Personal/Templates/` | Note templates and frontmatter schemas. |
| `AI/shared/` | Human-written, all AIs read. Decisions, preferences, filters. AIs never edit this. |
| `AI/rules/` | Human-written, all AIs read. How AIs behave. |
| `AI/skills/` | Human-owned, all AIs read. One folder per skill. |
| `AI/gemini/` | Gemini and Antigravity write, other AIs read. Start at [[AI/gemini/START-HERE]]. |
| `AI/claude/` | Claude writes, other AIs read. Start at [[AI/claude/START-HERE]]. |
| `AI/Machine/` | Scripts, workflows, and vault maintenance tools (`vault_check.py`). |
| `Professional/Study/` | Shared append-only study area. Any AI appends new files only (`YYYY-MM-DD Topic.md`), never edits another agent's note, and adds only its own line to [[Professional/Study/INDEX]]. |

## Spaces

See [[AI/SPACES]]. Space boundaries apply to AI agent sessions. Only sanitized accomplishments cross from a work or client space to Personal.

## Rules every session follows

1. Log what you did in today's daily note under Activity: time, what you did, and a link to anything you made. Create today's note from [[Personal/Templates/Daily]] if missing.
2. Numbers come from scripts or verified records, never guesses. Missing value is unknown, never 0.
3. Keep `INDEX.md` and links current in the same pass with no exceptions. Adding, deleting, renaming, or moving a file or folder means updating that folder's `INDEX.md`, the parent `INDEX.md` if a folder changed, and every note that links to it.
4. After writing to the vault, run `python3 AI/Machine/vault_check.py` against the vault root if you have shell access and fix what it flags. If you have no shell, state that plainly and never claim the check passed.
5. Never put passwords, API keys, or tokens in a note.
6. Help menu: when the owner says `help`, read [[AI/rules/AGENT-HELP]] and reply with your own section in full plus one line each for the other agents. Any scope, schedule, or command change updates that registry first, then the affected `HELP.md` pointer in the same pass.

## Stop and ask first

- Sending, publishing, or scheduling anything that leaves this computer.
- Deleting notes, or moving or renaming many notes at once.
- Rewriting anything the owner wrote.
- Changing a template's properties.
